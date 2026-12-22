import { Injectable, Logger } from "@nestjs/common";
import { existsSync, readFileSync } from "fs";
import { safeWriteFileSync } from "../../utils/safe-write";
import { ExtractReport, requireItemIndex } from "../../utils/extract-report";
import { ALL_SHOPS, ALL_ITEMS } from "../../constants/paths";
import { Shop, ShopItem, ShopVariant } from "../../types";
import { PageContentDumper, PageListDumper } from "../dumpers";
import { ItemsExtractor } from "./items.extractor";
import { PageTags } from "../../constants/tags";
import { parseWikitext } from "../../utils/wikitext-parser";
import { parseWikiNumber, wikiBool, wikiNumber, wikiString } from "../../utils/wiki-coercion";

function parseStoreItemGemw(val: unknown): boolean | undefined {
  if (val === null || val === undefined || val === "") return undefined;
  const lower = String(val).toLowerCase();
  if (lower === "no") return false;
  if (lower === "yes") return true;
  return undefined;
}

/**
 * Parses an explicit StoreLine price (`buy=` / `sell=`). Returns undefined for
 * absent or non-numeric values ("N/A", templates, "1000;200"). Thousands
 * separators are stripped ("1,300" → 1300). Only whole non-negative amounts
 * count: RS3 Marketplace rows use "-1" and real-money prices like "4.99".
 */
export function parseStorePrice(val: unknown): number | undefined {
  const n = parseWikiNumber(val);
  return n !== undefined && Number.isInteger(n) && n >= 0 ? n : undefined;
}

/** Store row templates: the generic {{StoreLine}} and the TzHaar shops' {{Tzhaar shop row}}. */
const STORE_ROW_TEMPLATES = ["storeline", "tzhaar shop row"];

const STORE_HEAD_RE = /\{\{\s*StoreTableHead\b/gi;

interface StoreTableSection {
  text: string;
  // Non-null when the table sits in a <tabber> tab other than the first one
  variantLabel: string | null;
}

/**
 * Splits the page into one chunk per {{StoreTableHead}} and tags chunks that are a
 * non-first tab of a <tabber> (e.g. "Karamja gloves", "Ironman" price tables).
 */
function splitStoreTables(pageText: string): StoreTableSection[] {
  const starts = [...pageText.matchAll(STORE_HEAD_RE)].map((m) => m.index);
  return starts.map((start, i) => {
    const text = pageText.slice(start, starts[i + 1] ?? pageText.length);
    const before = pageText.slice(0, start);
    const tabberStart = before.lastIndexOf("<tabber>");
    const inTabber = tabberStart >= 0 && before.lastIndexOf("</tabber>") < tabberStart;
    if (!inTabber) return { text, variantLabel: null };
    const tabText = before.slice(tabberStart);
    if (!tabText.includes("|-|")) return { text, variantLabel: null };
    const lastTab = tabText.slice(tabText.lastIndexOf("|-|") + 3);
    const label = lastTab.match(/^\s*([^=\n|{}<>]+?)\s*=/)?.[1] ?? "";
    return { text, variantLabel: label };
  });
}

function parseStoreRow(
  lineData: Record<string, unknown>,
  itemLookup: (name: string) => { id: number } | null,
): ShopItem | undefined {
  const name = String(lineData.name ?? "");
  const item = itemLookup(name)?.id;
  if (!item) return undefined;

  const shopItem: ShopItem = {
    baseQuantity: wikiNumber(lineData.stock),
    itemId: item,
    restockTime: wikiNumber(lineData.restock),
  };

  const buy = parseStorePrice(lineData.buy);
  if (buy !== undefined) shopItem.buyPrice = buy;

  const sell = parseStorePrice(lineData.sell);
  if (sell !== undefined) shopItem.sellPrice = sell;

  const cost = wikiNumber(lineData.cost);
  if (cost) shopItem.cost = cost;

  const gemw = parseStoreItemGemw(lineData.gemw);
  if (gemw !== undefined) shopItem.isOnGrandExchange = gemw;

  return shopItem;
}

export function parseShopFromContent(
  pageText: string,
  pageTitle: string,
  pageId: number,
  itemLookup: (name: string) => { id: number } | null,
): Shop | null {
  const parsed = parseWikitext(pageText);

  const headTemplates = parsed.getTemplates("storetablehead");
  if (!headTemplates.length) return null;

  const headData = headTemplates[0];

  const buyPercent = wikiNumber(headData.buymultiplier) / 1000;
  const sellPercent = wikiNumber(headData.sellmultiplier) / 1000;
  const buyChangePercent = wikiNumber(headData.delta) / 1000;

  // Tables outside a tabber (or in its first tab) are all part of the main inventory, as before;
  // later tabs become variants instead of duplicating every row into the inventory.
  const inventory: ShopItem[] = [];
  const variants: ShopVariant[] = [];
  for (const section of splitStoreTables(pageText)) {
    const sectionParsed = parseWikitext(section.text);
    const rows = sectionParsed.doc
      .templates()
      .map((t) => t.json() as Record<string, unknown>)
      .filter((t) => STORE_ROW_TEMPLATES.includes(String(t.template ?? "").toLowerCase()))
      .map((row) => parseStoreRow(row, itemLookup))
      .filter((v): v is ShopItem => v !== undefined);

    if (section.variantLabel === null) {
      inventory.push(...rows);
      continue;
    }
    const head = sectionParsed.getTemplates("storetablehead")[0] ?? {};
    variants.push({
      name: section.variantLabel || wikiString(head.namenotes).replace(/^\(|\)$/g, ""),
      buyPercent: wikiNumber(head.buymultiplier) / 1000,
      sellPercent: wikiNumber(head.sellmultiplier) / 1000,
      buyChangePercent: wikiNumber(head.delta) / 1000,
      currency: wikiString(head.currency),
      inventory: rows,
    });
  }

  // Enrich with {{Infobox Shop}} metadata (location, owner, members, etc.)
  const shopInfobox = parsed.getInfobox("shop");

  const currencyFromHead = wikiString(headData.currency);

  const shop: Shop = {
    name: pageTitle,
    pageId,
    buyPercent,
    sellPercent,
    buyChangePercent,
    location: shopInfobox ? wikiString(shopInfobox.location) : "",
    owner: shopInfobox ? wikiString(shopInfobox.owner) : "",
    isMembers: shopInfobox ? wikiBool(shopInfobox.members) : null,
    currency: currencyFromHead || (shopInfobox ? wikiString(shopInfobox.currency) : ""),
    specialty: shopInfobox ? wikiString(shopInfobox.special) : "",
    inventory,
    ...(variants.length && { variants }),
  };

  return shop;
}

@Injectable()
export class ShopsExtractor {
  private logger: Logger = new Logger(ShopsExtractor.name);

  private cachedShops: Shop[] | null = null;

  constructor(
    private itemExtractor: ItemsExtractor,
    private pageListDumper: PageListDumper,
    private readonly pageContentDumper: PageContentDumper,
  ) {}

  public async extractAllShops() {
    this.logger.log("Starting to extract shops");
    requireItemIndex(this.itemExtractor, "shops", ALL_ITEMS);

    const shopPages = await this.pageListDumper.getPagesFromTag(PageTags.SHOP);
    const shops: Shop[] = [];
    const report = new ExtractReport("shops", this.logger);
    for await (const page of shopPages) {
      const shop = await report.forPage(page, () => this.extractShopFromPageId(page.id));
      if (shop) {
        shops.push(shop);
      }
    }
    shops.sort((a, b) => a.name.localeCompare(b.name));

    if (shops.length) {
      await safeWriteFileSync(ALL_SHOPS, JSON.stringify(shops));
    }

    report.write();
    this.logger.log("Finished extracting shops");

    return shops;
  }

  public getAllShops(): Shop[] | null {
    if (!this.cachedShops) {
      const candidatePath = ALL_SHOPS;
      if (!existsSync(candidatePath)) {
        return null;
      }

      const pageContent = readFileSync(candidatePath, "utf8");
      let parsed = null;
      try {
        parsed = JSON.parse(pageContent);
      } catch (e) {
        this.logger.debug("all sets has invalid content", e);
      }
      this.cachedShops = parsed;
    }

    return this.cachedShops;
  }

  private async extractShopFromPageId(pageId: number): Promise<Shop | null> {
    const page = await this.pageContentDumper.getDBPageFromId(pageId);
    if (!page) {
      return null;
    }

    return parseShopFromContent(page.text!, page.title, page.id, (name) =>
      this.itemExtractor.getItemByName(name),
    );
  }
}
