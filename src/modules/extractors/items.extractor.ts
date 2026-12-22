import { Injectable, Logger } from "@nestjs/common";
import { existsSync, readFileSync } from "fs";
import { safeWriteFileSync } from "../../utils/safe-write";
import { ExtractReport } from "../../utils/extract-report";
import { hasTemplate } from "../../utils/brace-utils";
import { load } from "cheerio";
import { ALL_ITEMS, MODULES_FOLDER } from "../../constants/paths";
import { EquipmentStats, Item } from "../../types";
import { PageContentDumper, PageListDumper } from "../dumpers";
import { WikiRequestService } from "../wiki/wikiRequest.service";
import { parseWikitext } from "../../utils/wikitext-parser";
import {
  parseListValue,
  wikiBool,
  wikiId,
  wikiNumber,
  wikiString,
} from "../../utils/wiki-coercion";

/** `Module:GELimits/data.json` (item name -> GE buy limit); exists on both the OSRS and RS3 wikis. */
export const GELimitsModulePath = "/w/Module:GELimits/data.json";
/** Where the module dumper stores that page (`sanitizeModuleFilename("Module:GELimits/data.json")`). */
export const GELimitsModuleFile = "GELimits__data.json.lua";

const STRING_STAT_KEYS = new Set<keyof EquipmentStats>(["slot", "combatStyle"]);

const WikiToEquipmentStatsKeys: Record<string, keyof EquipmentStats> = {
  astab: "attackStab",
  aslash: "attackSlash",
  acrush: "attackCrush",
  amagic: "attackMagic",
  arange: "attackRanged",
  dstab: "defendStab",
  dslash: "defendSlash",
  dcrush: "defendCrush",
  dmagic: "defendMagic",
  drange: "defendRanged",
  str: "strength",
  rstr: "rangedStrength",
  mdmg: "magicDamage",
  prayer: "prayer",
  slot: "slot",
  speed: "speed",
  attackrange: "attackRange",
  combatstyle: "combatStyle",
};

/** An {{Infobox Item}} version, to pick its stats from a versioned {{Infobox Bonuses}}. */
export interface ItemVersion {
  /** The item infobox's version number (`id2` -> 2). */
  index: number;
  /** Its `versionN` label, matched against the bonuses infobox's own labels first. */
  name?: string;
}

/** The bonuses infobox version for an item version: same label, else same number. */
function bonusVersionIndex(bonusData: Record<string, string>, version: ItemVersion): number {
  const label = version.name?.trim().toLowerCase();
  if (label) {
    for (const [key, value] of Object.entries(bonusData)) {
      const m = key.match(/^version(\d+)$/);
      if (m && value?.trim().toLowerCase() === label) return Number(m[1]);
    }
  }
  return version.index;
}

/**
 * Equipment stats from the page's {{Infobox Bonuses}}. With a version, a versioned
 * value (`dstab2`) wins over the shared one (`dstab`).
 */
export function parseEquipmentStats(
  pageText: string,
  version?: ItemVersion,
): EquipmentStats | null {
  const parsed = parseWikitext(pageText);
  const bonusData = parsed.getInfobox("bonuses");
  if (!bonusData) return null;

  const n = version ? bonusVersionIndex(bonusData, version) : null;
  const stats: Partial<EquipmentStats> = {};
  for (const [wikiKey, ourKey] of Object.entries(WikiToEquipmentStatsKeys)) {
    const versioned = n != null ? bonusData[`${wikiKey}${n}`] : undefined;
    const rawValue = versioned !== undefined && versioned !== "" ? versioned : bonusData[wikiKey];
    if (STRING_STAT_KEYS.has(ourKey)) {
      (stats as Record<string, unknown>)[ourKey] = rawValue ?? "";
    } else {
      (stats as Record<string, unknown>)[ourKey] = wikiNumber(rawValue);
    }
  }

  return stats as EquipmentStats;
}

export const WikiToItemKeys: Record<string, keyof Item> = {
  gemwname: "geName",
  name: "name",
  image: "image",
  members: "isMembers",
  tradeable: "isTradeable",
  equipable: "isEquipable",
  stackable: "isStackable",
  exchange: "isOnGrandExchange",
  quest: "quest",
  edible: "isEdible",
  bankable: "isBankable",
  noteable: "isNoteable",
  stacksinbank: "stacksInBank",
  placeholder: "isPlaceholder",
  wornoptions: "wornOptions",
  options: "options",
  destroy: "drop",
  examine: "examine",
  value: "value",
  alchable: "isAlchable",
  respawn: "respawnTime",
  weight: "weight",
  id: "id",
};

/**
 * {{Infobox Item}} only sets `alchable` to opt out ("No"); items without it can be alched
 * (the template derives alch values from `value`).
 */
export function parseAlchable(val: unknown): boolean {
  if (val === null || val === undefined) return true;
  return String(val).trim().toLowerCase() !== "no";
}

/** "exchange = dmm": listed only on the Deadman Mode Grand Exchange. */
const isDmmExchange = (val: unknown) =>
  typeof val === "string" && val.trim().toLowerCase() === "dmm";

/**
 * Whether an `exchange` value means "on the Grand Exchange": OSRS writes
 * `yes`, the RS3 wiki writes `gemw` (it has a GE price page). `no`, `dmm`
 * and anything else are false.
 */
export function parseExchange(val: unknown): boolean {
  if (typeof val === "string" && val.trim().toLowerCase() === "gemw") return true;
  return wikiBool(val);
}

export function parseItemFromWikiData(
  parsed: Record<string, string>,
  pageTitle: string,
  pageText: string,
  pageAliases: string[],
  geLimitsRecord: Record<string, number>,
): Item[] {
  const hasMultiple = Object.keys(parsed).some((v) => v.endsWith("2"));

  let isInMainGame = true;

  // Skip removed items and jmod items
  if (
    "removal" in parsed ||
    pageTitle.includes("Redundant") ||
    pageTitle.startsWith("Sigil") ||
    hasTemplate(pageText, "Deadman seasonal") ||
    hasTemplate(pageText, "Beta") ||
    hasTemplate(pageText, "Gone")
  ) {
    isInMainGame = false;
  }

  const equipmentStats = parseEquipmentStats(pageText);
  const preferredName = parsed.gemwname || parsed.name;

  const baseId = wikiId(parsed.id);
  const baseItem: Item = {
    id: baseId.id,
    ...(baseId.historical && { historical: true }),
    aliases: pageAliases || [],
    name: preferredName,
    geName: wikiString(parsed.gemwname),
    examine: parsed.examine,
    image: parsed.image,
    isEquipable: wikiBool(parsed.equipable),
    isAlchable: parseAlchable(parsed.alchable),
    quest: wikiString(parsed.quest),
    isEdible: wikiBool(parsed.edible),
    isBankable: wikiBool(parsed.bankable, true),
    isNoteable: wikiBool(parsed.noteable),
    stacksInBank: wikiBool(parsed.stacksinbank, true),
    isPlaceholder: wikiBool(parsed.placeholder),
    wornOptions: parseListValue(parsed.wornoptions),
    isOnGrandExchange: parseExchange(parsed.exchange),
    ...(isDmmExchange(parsed.exchange) && { isOnDmmGrandExchange: true as const }),
    isTradeable: wikiBool(parsed.tradeable),
    isMembers: wikiBool(parsed.members),
    isStackable: wikiBool(parsed.stackable),
    drop: parsed.destroy,
    options: parseListValue(parsed.options),
    respawnTime: wikiNumber(parsed.respawn),
    relatedItems: [],
    value: wikiNumber(parsed.value),
    weight: wikiNumber(parsed.weight, 0),
    limit: geLimitsRecord[preferredName] || 0,
    isInMainGame,
    ...(equipmentStats && { equipmentStats }),
  };

  const candidateItems: Item[] = [];

  if (hasMultiple) {
    let allVariants: Item[] = [];
    Object.keys(parsed).forEach((key: string) => {
      const candidateKey = key.match(/\d+$/);
      const endIndex = candidateKey ? Number(candidateKey[0]) : 0;
      const baseKey = key.replace(/\d+$/, "");
      if (key === baseKey || endIndex === 0) {
        return;
      }

      if (!allVariants[endIndex]) {
        allVariants[endIndex] = { ...baseItem };
      }

      if (baseKey === "id") {
        // A version with its own id must not inherit the base version's flag.
        const { id, historical } = wikiId(parsed[key]);
        // An unparseable id yields 0, which drops the version below (as before).
        allVariants[endIndex].id = id;
        if (historical) allVariants[endIndex].historical = true;
        else delete allVariants[endIndex].historical;
        return;
      }

      let value;
      switch (baseKey) {
        case "value":
        case "weight":
        case "respawn":
          value = wikiNumber(parsed[key]);
          break;
        case "name":
          value = parsed[`gemwname${endIndex}`] || parsed[key];
          break;
        case "examine":
        case "destroy":
        case "image":
          value = parsed[key];
          break;
        case "quest":
          value = wikiString(parsed[key]);
          break;
        case "gemwname":
          value = wikiString(parsed[key]);
          allVariants[endIndex].name = parsed[key] || allVariants[endIndex].name;
          break;
        case "options":
        case "wornoptions":
          value = parseListValue(parsed[key]);
          break;
        case "exchange":
          value = parseExchange(parsed[key]);
          // A version's own exchange value replaces the base version's.
          if (isDmmExchange(parsed[key])) allVariants[endIndex].isOnDmmGrandExchange = true;
          else if (parsed[key]) delete allVariants[endIndex].isOnDmmGrandExchange;
          break;
        case "equipable":
        case "alchable":
        case "tradeable":
        case "stackable":
        case "members":
        case "edible":
        case "noteable":
        case "placeholder":
          value = wikiBool(parsed[key]);
          break;
        case "bankable":
        case "stacksinbank":
          value = wikiBool(parsed[key], true);
          break;
        default:
          break;
      }
      if (value !== undefined && value !== "") {
        allVariants[endIndex][WikiToItemKeys[baseKey] as keyof Item] = value as never;
      }
    });

    // Versioned {{Infobox Bonuses}} values (prayer2, dstab1...) belong to the matching version.
    if (equipmentStats) {
      allVariants.forEach((v, index) => {
        if (!v) return;
        const stats = parseEquipmentStats(pageText, { index, name: parsed[`version${index}`] });
        if (stats) v.equipmentStats = stats;
      });
    }

    allVariants = allVariants.filter((v) => v.id);

    const itemIds = allVariants.map((v) => v.id);
    allVariants.forEach((v) => {
      v.relatedItems = itemIds.filter((id) => v.id !== id);
      v.limit = v.limit || geLimitsRecord[v.name] || 0;
    });

    candidateItems.push(...allVariants);
  } else if (baseItem.id) {
    candidateItems.push(baseItem);
  }

  return candidateItems;
}

/**
 * Total order for all-items.json: name (missing names first), then id, then
 * the remaining fields, so the output no longer depends on page order.
 */
export function compareItems(a: Item, b: Item): number {
  return (
    (a.name ?? "").localeCompare(b.name ?? "") ||
    a.id - b.id ||
    Number(!!a.historical) - Number(!!b.historical) ||
    (a.geName ?? "").localeCompare(b.geName ?? "") ||
    JSON.stringify(a).localeCompare(JSON.stringify(b))
  );
}

/**
 * Drops records identical in every field (e.g. versions of one page that
 * share an id and differ only in fields we don't extract, or two clue-step
 * pages with the same item). Keeps the first occurrence.
 */
export function dedupeExactItems(items: Item[]): Item[] {
  const seen = new Set<string>();
  return items.filter((item) => {
    const key = JSON.stringify(item);
    if (seen.has(key)) return false;
    seen.add(key);
    return true;
  });
}

export function extractImagesFromHtml(html: string): Map<number, string> {
  const images = new Map<number, string>();
  if (!html) return images;

  const dom = load(html);
  const infoboxRows = dom(".infobox-item tr, table.infobox tr");
  let pendingImage: string | null = null;

  infoboxRows.each((_, row) => {
    const el = dom(row);
    const th = el.find("th");
    const td = el.find("td");

    // Check for an image row — it appears BEFORE the ID row in the HTML
    const img = el.find("img").first();
    if (img.length) {
      const src = img.attr("src") || "";
      const match = src.match(/\/([^/]+?\.(?:png|jpg|gif))/i);
      if (match) {
        pendingImage = "File:" + decodeURIComponent(match[1]);
      }
    }

    // When we hit an ID row, associate the pending image with this ID
    if (th.text().trim() === "ID" && td.length && pendingImage) {
      const idText = td.text().trim();
      const firstId = Number(idText.split(",")[0].trim());
      if (!isNaN(firstId)) {
        images.set(firstId, pendingImage);
      }
      pendingImage = null;
    }
  });

  return images;
}

/**
 * Parses `Module:GELimits/data.json` into an item name -> GE limit record.
 * Keeps numeric entries only (drops the `%LAST_UPDATE%` metadata keys).
 * Throws when the text is not a JSON object holding at least one limit.
 */
export function parseGELimits(text: string): Record<string, number> {
  const parsed: unknown = JSON.parse(text);
  if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) {
    throw new Error("GELimits module is not a JSON object");
  }
  const limits: Record<string, number> = {};
  for (const [name, limit] of Object.entries(parsed)) {
    if (!name.startsWith("%") && typeof limit === "number" && Number.isFinite(limit)) {
      limits[name] = limit;
    }
  }
  if (Object.keys(limits).length === 0) {
    throw new Error("GELimits module has no limits");
  }
  return limits;
}

/**
 * Loads the GE limits for a game: live `Module:GELimits/data.json` through the
 * game's wiki client, else the copy the module dumper last wrote to
 * `fallbackFile`. Throws when neither is usable, so the items step fails
 * instead of publishing every item with `limit = 0`.
 */
export async function loadGELimits(
  wiki: Pick<WikiRequestService, "getRawText">,
  fallbackFile: string,
  logger: Pick<Logger, "warn">,
): Promise<Record<string, number>> {
  let liveError: unknown = "empty response";
  const live = await wiki.getRawText(GELimitsModulePath, { action: "raw" });
  if (live) {
    try {
      return parseGELimits(live);
    } catch (e) {
      liveError = e;
    }
  }
  logger.warn(`GELimits module fetch failed (${String(liveError)}); trying ${fallbackFile}`);

  if (existsSync(fallbackFile)) {
    const text = readFileSync(fallbackFile, "utf8");
    try {
      const limits = parseGELimits(text);
      const updated = text.match(/"%LAST_UPDATE_F%"\s*:\s*"([^"]*)"/)?.[1] ?? "unknown date";
      logger.warn(`Using dumped GE limits from ${fallbackFile} (last updated ${updated})`);
      return limits;
    } catch (e) {
      throw new Error(
        `GE limits unavailable: live fetch failed and ${fallbackFile} is invalid (${String(e)})`,
      );
    }
  }
  throw new Error(`GE limits unavailable: live fetch failed and ${fallbackFile} does not exist`);
}

/** Item id -> item. A historical id reused by a current item resolves to the current one. */
export function buildItemIdMap(items: readonly Item[]): Map<number, Item> {
  const m: Map<number, Item> = new Map();
  items.forEach((i) => {
    // A historical id may have been reused by a current item: keep the current one.
    if (i.historical && m.has(i.id)) return;
    m.set(i.id, i);
  });
  return m;
}

/** How likely an item is to be the one a name refers to: current, main game, GE, tradeable. */
export function itemNameScore(item: Item): number {
  return (
    Number(!item.historical) * 5 +
    Number(item.isInMainGame) * 3 +
    Number(item.isOnGrandExchange) +
    Number(item.isTradeable)
  );
}

/** Item name -> item; on duplicate names the highest {@link itemNameScore} wins (first on ties). */
export function buildItemNameMap(items: readonly Item[]): Map<string, Item> {
  const m: Map<string, Item> = new Map();
  items.forEach((item) => {
    if (!m.has(item.name) || itemNameScore(item) > itemNameScore(m.get(item.name)!)) {
      // Item most likely to be current and used takes the place
      m.set(item.name, item);
    }
  });
  return m;
}

@Injectable()
export class ItemsExtractor {
  private logger: Logger = new Logger(ItemsExtractor.name);
  // Key = item name, value = GE limit
  private GELimitsRecord: Record<string, number> = {};

  private cachedItems: Item[] | null = null;
  private cachedGEItems: Item[] | null = null;

  constructor(
    private pageListDumper: PageListDumper,
    private readonly pageContentDumper: PageContentDumper,
    private readonly wikiRequestService: WikiRequestService,
  ) {}

  public async extractAllItems() {
    this.logger.log("Starting to extract all items");
    const itemsPageList = await this.pageListDumper.getPagesFromTag("item");

    this.GELimitsRecord = await loadGELimits(
      this.wikiRequestService,
      `${MODULES_FOLDER}/${GELimitsModuleFile}`,
      this.logger,
    );

    // Sequential: one page at a time, each isolated (a bad page is reported and
    // skipped instead of rejecting the whole Promise.all).
    const report = new ExtractReport("items", this.logger);
    const extracted: Item[] = [];
    for (const page of itemsPageList) {
      const pageItems = await report.forPage(page, () => this.extractItemFromPageId(page.id));
      if (pageItems) extracted.push(...pageItems.filter((v) => v));
    }
    const items = dedupeExactItems(extracted);

    this.logger.log("Completed extracting all items");

    items.sort(compareItems);
    report.write();
    if (items.length) {
      await safeWriteFileSync(ALL_ITEMS, JSON.stringify(items));
    } else {
      // An empty result almost always means the DB has no item page content
      // (e.g. a run against a fresh, not-yet-dumped database) — don't wipe a
      // previously good snapshot with [].
      this.logger.warn("No items extracted — keeping existing all-items.json");
    }
  }

  public getAllItems(): Item[] | null {
    if (!this.cachedItems) {
      const candidatePath = ALL_ITEMS;
      if (!existsSync(candidatePath)) {
        return null;
      }

      const pageContent = readFileSync(candidatePath, "utf8");
      let parsed = null;
      try {
        parsed = JSON.parse(pageContent);
      } catch (e) {
        this.logger.warn("all items has invalid content", e);
      }
      this.cachedItems = parsed;
    }

    return this.cachedItems;
  }

  private itemIdMap: Map<number, Item> | null = null;
  public getItemById(itemId: number): Item | undefined {
    if (!this.itemIdMap) {
      this.fillItemIdMap();
    }

    return this.itemIdMap?.get(itemId);
  }

  private fillItemIdMap() {
    this.itemIdMap = buildItemIdMap(this.getAllItems() ?? []);
    return this.itemIdMap;
  }

  public getGEItems() {
    if (!this.cachedGEItems) {
      const allItems = this.getAllItems();
      if (!allItems) {
        return null;
      }
      this.cachedGEItems = allItems.filter((i) => i.isOnGrandExchange && i.isInMainGame);
    }
    return this.cachedGEItems;
  }

  private itemNameMap: Map<string, Item> = new Map();

  public getItemByName(candidateName: string): Item | null {
    if (this.itemNameMap.size === 0) {
      this.itemNameMap = buildItemNameMap(this.getAllItems()!);
    }

    if (!this.itemNameMap.has(candidateName)) {
      return null;
    }
    return this.itemNameMap.get(candidateName) || null;
  }

  private async extractItemFromPageId(pageId: number): Promise<Item[] | null> {
    const page = await this.pageContentDumper.getDBPageFromId(pageId);
    if (!page) {
      return null;
    }

    const wikiParsed = parseWikitext(page.text!);
    const itemData = wikiParsed.getInfobox("item");
    if (!itemData) {
      console.warn(`Page not parsed: (${page.id}) ${page.title}`);
      return null;
    }

    const items = parseItemFromWikiData(
      itemData,
      page.title,
      page.text!,
      page.aliases || [],
      this.GELimitsRecord,
    );

    if (items.length > 0 && !items[0].image && page.html) {
      const htmlImages = extractImagesFromHtml(page.html);
      if (htmlImages.size > 0) {
        for (const item of items) {
          if (!item.image && htmlImages.has(item.id)) {
            item.image = htmlImages.get(item.id);
          }
        }
      }
    }

    return items;
  }
}
