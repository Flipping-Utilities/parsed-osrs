import { PageTags } from "../../constants/tags";
import { Injectable, Logger } from "@nestjs/common";
import { existsSync, readFileSync } from "fs";
import { safeWriteFileSync } from "../../utils/safe-write";
import { ExtractReport } from "../../utils/extract-report";
import { ALL_SPAWNS } from "../../constants/paths";
import { ItemSpawn } from "../../types";
import { PageContentDumper, PageListDumper } from "../dumpers";
import { firstListNumber, wikiBool, wikiNumber } from "../../utils/wiki-coercion";
import { parseWikitext } from "../../utils/wikitext-parser";

@Injectable()
export class SpawnExtractor {
  private logger: Logger = new Logger(SpawnExtractor.name);
  private cachedSpawns: ItemSpawn[] | null = null;
  constructor(
    private readonly pageListDumper: PageListDumper,
    private readonly pageContentDumper: PageContentDumper,
  ) {}

  public async extractAllItemSpawns() {
    this.logger.log("Start: extracting spawns");
    const itemsPageList = await this.pageListDumper.getPagesFromTag(PageTags.ITEM_SPAWN);

    const spawns: ItemSpawn[] = [];
    const report = new ExtractReport("spawn", this.logger);
    for await (const page of itemsPageList) {
      const spawnsFromPage = await report.forPage(page, () =>
        this.extractSpawnsFromPageId(page.id, report),
      );
      if (spawnsFromPage) {
        spawns.push(...spawnsFromPage.filter((v) => v));
      }
    }
    spawns.sort((a, b) => a.id - b.id);
    report.write();
    this.logger.log("End: extracting spawns");

    await safeWriteFileSync(ALL_SPAWNS, JSON.stringify(spawns));
  }

  public getAllSpawns(): ItemSpawn[] | null {
    if (!this.cachedSpawns) {
      const candidatePath = ALL_SPAWNS;
      if (!existsSync(candidatePath)) {
        return null;
      }

      const pageContent = readFileSync(candidatePath, "utf8");
      let parsed: ItemSpawn[] | null = null;
      try {
        parsed = JSON.parse(pageContent);
      } catch (e) {
        this.logger.warn("all spawns has invalid content", e);
      }
      this.cachedSpawns = parsed;
    }

    return this.cachedSpawns;
  }

  private async extractSpawnsFromPageId(
    pageId: number,
    report?: ExtractReport,
  ): Promise<ItemSpawn[] | null> {
    const page = await this.pageContentDumper.getDBPageFromId(pageId);
    if (!page) {
      return null;
    }
    const parsed = parseItemSpawns(page.text!);
    if (!parsed) {
      this.logger.warn("No item infobox for page: " + pageId);
      return null;
    }
    if (parsed.unresolved.length) {
      const names = parsed.unresolved.join(", ");
      this.logger.warn(
        `Item spawn names matching no item id on "${page.title}" (${page.id}), skipped: ${names}`,
      );
      report?.warn(page, "spawn name matches no item id; spawns skipped", parsed.unresolved);
    }
    return parsed.spawns;
  }
}

/**
 * One `{{ItemSpawnLine}}` coordinate: `x,y` optionally followed by `key:value`
 * pairs (`qty:3`, `qty:1-5`, `respawn:90`, `notes:(on table)`). A quantity
 * range keeps its lower bound; anything unparseable defaults to 1.
 */
export function parseSpawnCoordinate(
  raw: string,
): { x: number; y: number; quantity: number } | null {
  const [xs, ys, ...rest] = raw.split(",").map((p) => p.trim());
  if (!/^\d+$/.test(xs ?? "") || !/^\d+$/.test(ys ?? "")) return null;
  let quantity = 1;
  for (const pair of rest) {
    const m = pair.match(/^qty\s*:\s*(\d+)/i);
    if (m) quantity = Number(m[1]) || 1;
  }
  return { x: Number(xs), y: Number(ys), quantity };
}

export interface ItemSpawnParseResult {
  spawns: ItemSpawn[];
  /** Spawn-line names that match no item id on the page (their spawns are skipped). */
  unresolved: string[];
}

/**
 * Item spawns from an item page's `{{ItemSpawnLine}}` templates, with each
 * line's `name` resolved to an id from the page's {{Infobox Item}} (base or
 * versioned `idN`/`nameN`). A name that matches nothing falls back to the
 * page's id only when the page has exactly one; otherwise the line is skipped
 * and reported in `unresolved` (it used to silently take the first version's
 * id). Returns null when the page has no item infobox.
 */
export function parseItemSpawns(pageText: string): ItemSpawnParseResult | null {
  const meta = parseWikitext(pageText);

  const itemInfobox = meta.getInfobox("item");
  if (!itemInfobox) {
    return null;
  }

  const itemIds: Record<string, number> = {};
  if (itemInfobox.id) {
    itemIds[(itemInfobox.name ?? "").toLowerCase()] = firstListNumber(itemInfobox.id);
  } else {
    // Item variations
    Object.keys(itemInfobox)
      .filter((key) => /^id\d*$/.test(key))
      .forEach((idKey) => {
        const postfix = idKey.substring("id".length);
        let nameKey = "name" + postfix;
        if (!itemInfobox[nameKey]) {
          nameKey = "name";
        }
        itemIds[(itemInfobox[nameKey] ?? "").toLowerCase()] = firstListNumber(itemInfobox[idKey]);
      });
  }
  // Id 0 is a real item (Dwarf remains), so test presence, not truthiness.
  const distinctIds = [...new Set(Object.values(itemIds))];

  const unresolved = new Set<string>();
  const resolve = (name: string): number | null => {
    const key = name.trim().toLowerCase();
    if (Object.hasOwn(itemIds, key)) return itemIds[key];
    if (distinctIds.length === 1) return distinctIds[0];
    unresolved.add(name);
    return null;
  };

  const spawns = meta.getTemplates("itemspawnline").flatMap((itemSpawnLine): ItemSpawn[] => {
    const data = itemSpawnLine as Record<string, unknown>;
    const spawnList = data.list;
    if (!Array.isArray(spawnList)) return [];
    const name = String(data.name ?? "");
    const id = resolve(name);
    if (id === null) return [];
    const plane = wikiNumber(data.plane);
    return spawnList.flatMap((spawnLine: string): ItemSpawn[] => {
      const coord = parseSpawnCoordinate(String(spawnLine));
      if (!coord) return [];
      return [
        {
          id,
          name,
          quantity: coord.quantity,
          x: coord.x,
          y: coord.y,
          plane,
          location: String(data.location ?? ""),
          members: wikiBool(data.members),
        },
      ];
    });
  });

  return { spawns, unresolved: [...unresolved] };
}
