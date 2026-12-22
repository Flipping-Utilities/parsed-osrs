import { Injectable, Logger } from "@nestjs/common";
import { existsSync, mkdirSync, readdirSync, readFileSync, statSync, unlinkSync } from "fs";
import path from "path";
import { MODULES_FOLDER } from "../../constants/paths";
import { safeWriteFileSync } from "../../utils/safe-write";
import { ModulePageInfo, WikiRequestService } from "../wiki/wikiRequest.service";

// MediaWiki allows up to 50 pageids per request for anonymous/bot users
// without the `max` limit. Match MAX_PAGEIDS_PER_REQUEST in WikiRequestService
// so we chunk explicitly here (rather than relying on the service's internal
// chunking) — that way progress logs are per-batch.
const MODULE_BATCH_SIZE = 50;

// MediaWiki Module namespace index
const MODULE_NAMESPACE = 828;

const MODULE_INDEX_FILENAME = ".module-index.json";

/**
 * Stale files are only pruned when the listing has at least this share of
 * the modules the previous run knew about, so a truncated listing can never
 * wipe the folder.
 */
const MIN_LISTING_SHARE_FOR_PRUNE = 0.8;

// Characters that Windows forbids in filenames (NTFS / FAT). Wiki titles
// routinely contain `:` (namespace prefixes like `User:Foo` embedded in
// subpage paths) which would cause ENOENT on Windows if left as-is.
const WINDOWS_RESERVED_CHARS = /[:<>"|?*]/g;

// Trailing whitespace and dots are silently stripped by the Win32 file API
// (CreateFile & friends) on directory lookups, even though NTFS itself can
// store them — Node's fs.writeFileSync bypasses the normalisation via the
// `\\?\` prefix, so a file written as `Foo.` is recorded with the dot intact.
// Any tool that goes through Win32 (git, cmd, Explorer) then looks up
// `Foo` and fails, producing the classic `No such file or directory` error
// on `git add`. Stripping them here keeps the on-disk name addressable.
const WINDOWS_TRIM_TRAILING = /[\s.]+$/;

/**
 * Modules that are not dumped (and whose old files are pruned):
 * - `Module:Sandbox`, `Module:Sandbox/*` (and the odd `Module:Module:Sandbox/*`)
 *   and user sandboxes (`Module:User:*`, `Module:Foo/User:*`).
 * - Wiki price/volume data modules (`GEPrices*`, `GEVolumes*`, `LastPrices*`,
 *   incl. `GEPricesByIDs`, the FSW/HCW variants and their `/doc` pages) and
 *   any other HCW data module. They change every day, dominate the daily
 *   diff, nothing in this repo reads them, and papi already serves the data.
 *
 * `Module:GELimits/data.json` and other data modules are kept.
 */
const EXCLUDED_MODULE_PATTERNS: RegExp[] = [
  /^Module:(Module:)?Sandbox(\/|$)/i,
  /^Module:User:/i,
  /\/User:/i,
  /^Module:(GEPrices|GEVolumes|LastPrices)/,
  /^Module:[^/]*HCW[^/]*\/data/,
];

export function isExcludedModule(title: string): boolean {
  return EXCLUDED_MODULE_PATTERNS.some((re) => re.test(title));
}

/**
 * Strips the `Module:` namespace prefix and flattens a wiki page title into a
 * single safe `.lua` filename.
 *
 * - `/` and `\` (path separators) → `__`, matching the historical convention
 *   that keeps each module as a flat file rather than nested directories.
 * - Windows-reserved characters (`: < > " | ? *`) → `_`. These appear in real
 *   wiki titles — `:` especially (`User:Spoiledduc`, `Template:Foo`, even
 *   `Module:Module:Sandbox/…`) and would crash `writeFileSync` on Windows.
 * - `../` traversal sequences are removed entirely.
 * - Trailing whitespace and dots are stripped — see {@link WINDOWS_TRIM_TRAILING}.
 * - `.lua` extension is appended last. Module: namespace pages on MediaWiki
 *   are always Lua (Scribunto), so the extension matches the file's actual
 *   content type. Applied after the trailing-dot strip so a title like
 *   `Module:Foo.` sanitises to `Foo.lua`, not `Foo..lua`.
 *
 * Exported so it can be unit-tested without touching the filesystem.
 */
export function sanitizeModuleFilename(title: string): string {
  const base = title
    .replace(/^Module:/, "")
    .replace(/\.\.\//g, "")
    .replace(/[\\/]/g, "__")
    .replace(WINDOWS_RESERVED_CHARS, "_")
    .replace(WINDOWS_TRIM_TRAILING, "");
  return `${base}.lua`;
}

export interface ModuleDumpStats {
  listed: number;
  excluded: number;
  fetched: number;
  written: number;
  failed: number;
  pruned: number;
}

/**
 * Dumps Module: namespace sources to `<modulesFolder>/<title>.lua`.
 *
 * The RS3 pipeline uses the {@link Rs3ModuleDumper} subclass, which only
 * swaps the wiki client and the output folder.
 */
@Injectable()
export class ModuleDumper {
  private logger = new Logger(this.constructor.name);

  constructor(private readonly wikiRequestService: WikiRequestService) {}

  protected get modulesFolder(): string {
    return MODULES_FOLDER;
  }

  // Sidecar JSON written next to the module files: maps `Module:Title` to the
  // revision id of the source currently on disk.
  private get moduleIndexFile(): string {
    return path.join(this.modulesFolder, MODULE_INDEX_FILENAME);
  }

  /**
   * Dumps the raw source of the Module: pages whose revision changed.
   *
   * 1. **List with revids, no content.** `generator=allpages&prop=info`
   *    returns every module with its `lastrevid`, 500 per request.
   * 2. **Fetch only what changed.** A module is fetched when its `lastrevid`
   *    differs from the sidecar `.module-index.json` or its file is missing,
   *    in batches of 50 via `queryPagesByIds` (which follows `continue`, so
   *    large modules are not dropped). Excluded modules
   *    ({@link isExcludedModule}) are never fetched.
   * 3. **Prune.** Files in the folder that the current module set does not
   *    produce (deleted or excluded modules, old naming schemes) are deleted,
   *    and the index forgets modules that are gone. Skipped when the listing
   *    is empty or much smaller than the previous index.
   *
   * Throttling / retries / User-Agent are handled centrally by
   * {@link WikiRequestService}.
   */
  async dumpAllModules(): Promise<ModuleDumpStats> {
    this.logger.log("Start: Dumping all modules");
    const listed = await this.wikiRequestService.queryModulePages(MODULE_NAMESPACE);
    const modules = listed.filter((m) => !isExcludedModule(m.title));
    const stats: ModuleDumpStats = {
      listed: listed.length,
      excluded: listed.length - modules.length,
      fetched: 0,
      written: 0,
      failed: 0,
      pruned: 0,
    };
    if (listed.length === 0) {
      this.logger.warn("Module listing is empty; leaving the modules folder untouched");
      return stats;
    }

    mkdirSync(this.modulesFolder, { recursive: true });
    const knownRevisions = this.loadModuleIndex();
    const previousIndexSize = Object.keys(knownRevisions).length;

    const toFetch = modules.filter(
      (m) => knownRevisions[m.title] !== m.lastrevid || !existsSync(this.toFilePath(m.title)),
    );
    this.logger.log(
      `Found ${listed.length} modules (${stats.excluded} excluded), ${toFetch.length} changed`,
    );

    const listedTitles = new Set(modules.map((m) => m.title));
    for (let i = 0; i < toFetch.length; i += MODULE_BATCH_SIZE) {
      const chunk = toFetch.slice(i, i + MODULE_BATCH_SIZE);
      const { pages, failed } = await this.wikiRequestService.queryPagesByIds(
        chunk.map((m) => m.pageid),
      );
      stats.fetched += pages.length;
      stats.failed += failed.length;

      for (const page of pages) {
        const source = page.rawContent;
        // Empty source (a genuinely empty page): nothing to write.
        if (!source) continue;
        // Renamed between listing and fetch: picked up next run.
        if (!listedTitles.has(page.pagename)) continue;

        try {
          const filePath = this.toFilePath(page.pagename);
          mkdirSync(path.dirname(filePath), { recursive: true });
          await safeWriteFileSync(filePath, source);
          knownRevisions[page.pagename] = page.revid;
          stats.written++;
        } catch (e) {
          stats.failed++;
          this.logger.warn(
            `Failed to write module ${page.pagename} → ${this.toFilePath(
              page.pagename,
            )}: ${e instanceof Error ? e.message : String(e)}`,
          );
        }
      }

      this.logger.debug(
        `Modules: ${Math.min(i + MODULE_BATCH_SIZE, toFetch.length)}/${toFetch.length} ` +
          `(fetched ${stats.fetched}, written ${stats.written}, failed ${stats.failed})`,
      );
    }

    if (listed.length >= previousIndexSize * MIN_LISTING_SHARE_FOR_PRUNE) {
      for (const title of Object.keys(knownRevisions)) {
        if (!listedTitles.has(title)) delete knownRevisions[title];
      }
      stats.pruned = this.pruneStaleFiles(modules);
    } else {
      this.logger.warn(
        `Module listing has ${listed.length} modules but the index knew ${previousIndexSize}; ` +
          "skipping stale-file pruning",
      );
    }

    await this.saveModuleIndex(knownRevisions);
    this.logger.log(
      `End: Dumping all modules (listed ${stats.listed}, excluded ${stats.excluded}, ` +
        `fetched ${stats.fetched}, written ${stats.written}, failed ${stats.failed}, ` +
        `pruned ${stats.pruned})`,
    );
    return stats;
  }

  /**
   * Deletes regular files in the modules folder that no current module maps
   * to (deleted/excluded modules and files from older naming schemes).
   */
  private pruneStaleFiles(modules: ModulePageInfo[]): number {
    const expected = new Set(modules.map((m) => sanitizeModuleFilename(m.title)));
    expected.add(MODULE_INDEX_FILENAME);
    let pruned = 0;
    for (const name of readdirSync(this.modulesFolder)) {
      if (expected.has(name)) continue;
      const filePath = path.join(this.modulesFolder, name);
      if (!statSync(filePath).isFile()) continue;
      unlinkSync(filePath);
      pruned++;
    }
    if (pruned > 0) this.logger.log(`Pruned ${pruned} stale module file(s)`);
    return pruned;
  }

  /**
   * Maps a wiki page title (Module:Foo/Bar) to an output file path via
   * {@link sanitizeModuleFilename}.
   */
  private toFilePath(title: string): string {
    return path.join(this.modulesFolder, sanitizeModuleFilename(title));
  }

  /**
   * Reads the persisted `{ title: revid }` map. Missing or malformed file →
   * empty map (next dump treats every module as new, which is the safe
   * fallback).
   */
  private loadModuleIndex(): Record<string, number> {
    if (!existsSync(this.moduleIndexFile)) return {};
    try {
      const raw = readFileSync(this.moduleIndexFile, "utf-8");
      const parsed = JSON.parse(raw);
      return parsed && typeof parsed === "object" ? parsed : {};
    } catch (e) {
      this.logger.warn(
        `Failed to read module index at ${this.moduleIndexFile}; treating all modules as changed`,
        e,
      );
      return {};
    }
  }

  private async saveModuleIndex(index: Record<string, number>): Promise<void> {
    await safeWriteFileSync(this.moduleIndexFile, JSON.stringify(index, null, 2));
  }
}
