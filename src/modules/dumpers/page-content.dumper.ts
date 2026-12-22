import { PageTags } from "../../constants/tags";
import { Injectable, Logger } from "@nestjs/common";
import { load } from "cheerio";
import { and, eq, inArray, isNotNull, isNull, ne, or } from "drizzle-orm";
import { existsSync, readFileSync } from "fs";
import path from "path";
import { WIKI_PAGES_FOLDER } from "../../constants/paths";
import { DatabaseService } from "../database/database.service";
import { PageTag, WikiPage } from "../database/schema";
import { WikiPageWithContent, WikiRequestService } from "../wiki/wikiRequest.service";
import { refreshChangedPages } from "./refresh-changed-pages";

// Chunk size for batched page fetches; must match MAX_PAGEIDS_PER_REQUEST
// in WikiRequestService. Kept here as a local constant for clarity.
const PAGE_FETCH_CHUNK = 50;

// SQLite's default limit is 999 bound variables per statement.
const ID_CHUNK = 500;

/**
 * Refuse to delete when this share of one fetch batch comes back `missing`:
 * that smells like a wrong wiki or an API hiccup, not a wave of deletions.
 */
const MAX_MISSING_SHARE = 0.5;
const MIN_MISSING_FOR_GUARD = 10;

/** Outcome of {@link PageContentDumper.dumpPagesByIds}. */
export interface DumpPagesResult {
  fetched: WikiPageWithContent[];
  /** Pages the wiki reports as deleted; their rows and tags were removed. */
  removed: number[];
  /** Pages that never came back; they stay dirty and are retried next run. */
  failed: number[];
}

/**
 * Fetches page wikitext into the `wiki_page` table.
 *
 * The RS3 pipeline uses the {@link Rs3PageContentDumper} subclass, which only
 * swaps the wiki client, the database and the legacy output paths.
 */
@Injectable()
export class PageContentDumper {
  protected logger = new Logger(this.constructor.name);
  private db: ReturnType<DatabaseService["getDb"]>;

  constructor(
    private WikiRequestService: WikiRequestService,
    private DatabaseService: DatabaseService,
  ) {
    this.db = this.DatabaseService.getDb();
  }

  /** Where the legacy Special:Export XML (`wiki-export.xml`) is read from. */
  protected get outputDir(): string {
    return "./output";
  }

  /** Folder of the legacy per-page JSON dumps read by {@link getPageFromId}. */
  protected get wikiPagesFolder(): string {
    return WIKI_PAGES_FOLDER;
  }

  /**
   * Imports a Special:Export XML dump (`<outputDir>/wiki-export.xml`) into
   * the DB. Not part of the daily pipeline; kept for manual cold loads.
   */
  async dumpAllWikiPages(): Promise<void> {
    await this.parseWikiDump();
  }

  /**
   * Re-fetch every page that has text but whose stored revision is not the
   * one last fully fetched: `full_revision_id IS NULL` (invalidated by a full
   * refresh or never stamped) or `revision_id <> full_revision_id` (bumped by
   * recentchanges). A run that died mid-fetch leaves exactly these rows, so
   * running this every time makes the dump self-healing.
   */
  async dumpDirtyPages(): Promise<DumpPagesResult> {
    const toUpdate = await this.db
      .select({ id: WikiPage.id })
      .from(WikiPage)
      .where(
        and(
          isNotNull(WikiPage.text),
          or(
            isNull(WikiPage.fullfetchRevisionId),
            isNull(WikiPage.revisionId),
            ne(WikiPage.revisionId, WikiPage.fullfetchRevisionId),
          ),
        ),
      );

    this.logger.log(`Dirty pages: ${toUpdate.length} to re-fetch`);
    return this.dumpPagesByIds(
      toUpdate.map((p) => p.id),
      "Dumping dirty pages",
    );
  }

  async dumpMonstersPages() {
    this.logger.log(`Start: Dumping monster pages`);
    const monsterPages = await this.db
      .select({ id: PageTag.wikiPageId })
      .from(PageTag)
      .where(eq(PageTag.tag, PageTags.MONSTER));

    await this.dumpPagesByIds(
      monsterPages.map((p) => p.id),
      "Dumping monster pages",
    );

    this.logger.log(`Done: Dumping monster pages`);
  }

  /** Re-fetch tracked pages edited on the wiki since the previous dump. */
  async refreshChangedPages(since: Date | null): Promise<void> {
    await refreshChangedPages({
      db: this.db,
      wiki: this.WikiRequestService,
      logger: this.logger,
      since,
      dumpPagesByIds: (ids, label) => this.dumpPagesByIds(ids, label),
    });
  }

  async dumpPagesWithMissingContent() {
    this.logger.log(`Start: Dumping pages with missing text`);
    const toUpdate = await this.db
      .select({ id: WikiPage.id })
      .from(WikiPage)
      .where(isNull(WikiPage.text));

    this.logger.debug(`Found ${toUpdate.length} pages with missing text`);
    await this.dumpPagesByIds(
      toUpdate.map((p) => p.id),
      "Dumping missing-text pages",
    );

    this.logger.log(`Done: Dumping pages with missing text`);
  }

  /**
   * Fetch content for the given page IDs in batches of
   * {@link PAGE_FETCH_CHUNK} (≤50 per API request) and persist each batch
   * before moving on. Pages whose stored revision already matches their last
   * full-fetch revision are skipped. Pages the wiki reports as missing are
   * deleted (row + tags) so they stop being extracted. Throttling is handled
   * centrally in {@link WikiRequestService}.
   */
  async dumpPagesByIds(pageIds: number[], label = "Dumping pages"): Promise<DumpPagesResult> {
    const result: DumpPagesResult = { fetched: [], removed: [], failed: [] };
    if (pageIds.length === 0) return result;

    // Chunk the "already up to date?" check to stay under SQLite's 999-variable
    // limit. Each inArray value is one bound variable, so 500 per chunk is safe.
    const upToDateSet = new Set<number>();
    for (let i = 0; i < pageIds.length; i += ID_CHUNK) {
      const chunk = pageIds.slice(i, i + ID_CHUNK);
      const rows = await this.db
        .select({ id: WikiPage.id })
        .from(WikiPage)
        .where(
          and(inArray(WikiPage.id, chunk), eq(WikiPage.revisionId, WikiPage.fullfetchRevisionId)),
        );
      for (const r of rows) upToDateSet.add(r.id);
    }
    const toFetch = pageIds.filter((id) => !upToDateSet.has(id));

    if (toFetch.length === 0) {
      this.logger.debug(`${label}: nothing to do (${pageIds.length} already up to date)`);
      return result;
    }

    for (let i = 0; i < toFetch.length; i += PAGE_FETCH_CHUNK) {
      const chunk = toFetch.slice(i, i + PAGE_FETCH_CHUNK);
      const { pages, missing, failed } = await this.WikiRequestService.queryPagesByIds(chunk);
      await this.persistPages(pages);
      await this.removeMissingPages(missing, chunk.length);
      result.fetched.push(...pages);
      result.removed.push(...missing);
      result.failed.push(...failed);
      this.logger.debug(
        `${label}: ${i + chunk.length} / ${toFetch.length} (fetched ${pages.length}, ` +
          `missing ${missing.length}, failed ${failed.length})`,
      );
    }
    if (result.failed.length > 0) {
      this.logger.error(
        `${label}: ${result.failed.length} page(s) could not be fetched and stay dirty: ` +
          result.failed.slice(0, 20).join(", "),
      );
    }
    return result;
  }

  /** DB errors propagate: a silently dropped batch would look "fetched". */
  private async persistPages(pages: WikiPageWithContent[]): Promise<void> {
    if (pages.length === 0) return;
    await this.db.batch(
      // @ts-expect-error - drizzle batch typing is overly strict across versions
      pages.map((page) => {
        const updates: Record<string, unknown> = {
          text: page.rawContent,
          revisionId: page.revid,
          fullfetchRevisionId: page.revid,
        };
        // Only overwrite html when we actually fetched it (batched
        // queryPagesByIds intentionally returns empty content).
        if (page.content) {
          updates.html = page.content;
        }
        return this.db
          .update(WikiPage)
          .set(updates as never)
          .where(eq(WikiPage.id, page.pageid));
      }),
    );
    this.logger.debug(`Persisted ${pages.length} pages`);
  }

  /**
   * Drop pages the wiki reports as missing (deleted, or merged away): their
   * tags and their row, so no extractor (including the all-pages template
   * extractor) sees them again. If the page comes back, the page-list dumps
   * re-register it.
   */
  private async removeMissingPages(ids: number[], requested: number): Promise<void> {
    if (ids.length === 0) return;
    if (ids.length >= MIN_MISSING_FOR_GUARD && ids.length > requested * MAX_MISSING_SHARE) {
      throw new Error(
        `${ids.length} of ${requested} requested pages came back missing; refusing to ` +
          "delete them (wrong wiki or API problem?)",
      );
    }
    this.logger.warn(
      `Removing ${ids.length} page(s) deleted on the wiki: ${ids.slice(0, 20).join(", ")}`,
    );
    await this.db.delete(PageTag).where(inArray(PageTag.wikiPageId, ids));
    await this.db.delete(WikiPage).where(inArray(WikiPage.id, ids));
  }

  async parseWikiDump() {
    await new Promise((r) => setTimeout(r, 1000));
    const outputPath = path.join(this.outputDir, `wiki-export.xml`);
    // Todo: Get the dump from the latest file / query
    const content = readFileSync(outputPath, "utf-8");
    const dom = load(content);
    const total = dom("page").length;

    // Map all pages to entities
    const pageEntities = Array.from(dom("page")).map((pageThing, i) => {
      if (i === 0 || i % 1000 === 0) {
        this.logger.log(`Processed ${i} / ${total} pages`);
      }

      const page = load(pageThing);
      const title = page("title").text();
      const pageId = page("id").first().text();
      const revision = page("revision>id").text();
      const parentId = page("revision>parentid").first().text();
      const timestamp = new Date(page("revision>timestamp").first().text());
      const content = page("text").text();

      return {
        id: Number(pageId),
        title: title,
        revisionId: Number(revision),
        parentId: parentId ? Number(parentId) : null,
        timestamp,
        text: content,
      } as Partial<typeof WikiPage.$inferSelect> & typeof WikiPage.$inferInsert;
    });

    // Bulk insert/update
    try {
      // Split into chunks of 1000 to avoid hitting SQLite limits
      const chunkSize = 1000;
      for (let i = 0; i < pageEntities.length; i += chunkSize) {
        const chunk = pageEntities.slice(i, i + chunkSize);
        await this.db.batch(
          // @ts-ignore
          chunk.map((page) =>
            this.db
              .insert(WikiPage)
              .values(page)
              .onConflictDoUpdate({
                target: WikiPage.id,
                set: {
                  id: page.id,
                  title: page.title,
                  revisionId: page.revisionId,
                  parentId: page.parentId,
                  text: page.text,
                  timestamp: page.timestamp,
                },
              }),
          ),
        );
        console.log(
          `Processed chunk ${i / chunkSize + 1} of ${Math.ceil(pageEntities.length / chunkSize)}`,
        );
      }
      console.log("Done!");
    } catch (e) {
      console.error("Bulk insert/update failed:", e);
    }
  }

  public async getDBPageFromId(pageId: number): Promise<typeof WikiPage.$inferSelect | undefined> {
    const pages = await this.db.select().from(WikiPage).where(eq(WikiPage.id, pageId)).limit(1);
    return pages?.[0];
  }

  public getPageFromId(pageId: number): WikiPageWithContent | null {
    const candidatePath = this.getPathFromPageId(pageId);
    if (!existsSync(candidatePath)) {
      return null;
    }

    const pageContent = readFileSync(candidatePath, "utf8");
    let parsed = null;
    try {
      parsed = JSON.parse(pageContent);
    } catch (e) {
      this.logger.warn("Page has invalid content", pageId, e);
    }
    return parsed;
  }

  private getPathFromPageId(pageId: number): string {
    return `${this.wikiPagesFolder}/${pageId}.json`;
  }
}
