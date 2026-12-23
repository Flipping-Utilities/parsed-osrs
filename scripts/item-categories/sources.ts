/**
 * Loads every local wiki source the item-category builder reads. No network:
 *
 * - `data/database.sqlite` (`DB_PATH`) — mainspace wikitext (item pages, Collection log page)
 * - `output/item-categories/templates.json` — navbox `Template:` sources, written by
 *   `npm run fetch:templates` (the DB holds no ns 10 pages); see templates.ts
 * - `data/modules/Collection log__data.json.lua` — Module:Collection log/data.json (item → clog tabs)
 * - `data/items/*.json`, `data/monsters/all-monsters.json` — extractor output
 */
import { createClient } from "@libsql/client";
import { existsSync, readFileSync } from "node:fs";
import path from "node:path";

import { type Item } from "../../src/types/item";
import { findTemplates, parseTemplateFields } from "../../src/utils/brace-utils";
import { isNavboxSource, loadTemplateSources } from "./templates";
import {
  type Navbox,
  extractCategories,
  extractTemplateNames,
  normTitle,
  parseNavbox,
} from "./wikitext";

const ROOT = path.resolve(__dirname, "../..");
const DATA = process.env.DATA_FOLDER_PATH ?? path.join(ROOT, "data");
export const DB_FILE = process.env.DB_PATH || path.join(DATA, "database.sqlite");

export interface RecipeSkill {
  name: string;
  lvl: number;
  xp: number;
}
export interface Recipe {
  inputs: Array<{ id: number; quantity: number }>;
  outputs: Array<{ id: number; quantity: number }>;
  skills: RecipeSkill[];
  toolIds?: number[];
  facility?: string;
  members?: boolean;
}
export interface MonsterDrop {
  name: string;
  itemId?: number;
  rarity?: string;
}
export interface Monster {
  id: number;
  name: string;
  combatLevel?: number;
  slayerLevel?: number;
  slayerCategory?: string;
  drops?: MonsterDrop[];
}
export interface SkillResource {
  name: string;
  skill: string;
  drops?: Array<{ name: string; itemId?: number }>;
}
export interface ItemSet {
  id: number;
  name: string;
  componentIds: number[];
}

export interface ItemPage {
  pageId: number;
  title: string;
  /** Explicit `[[Category:]]` tags in the page wikitext. */
  categories: string[];
  /** Every template name transcluded on the page. */
  templates: string[];
  /** Raw infobox `|update =` (release update name), useful for audit. */
  text: string;
}

export interface WikiSources {
  items: Item[];
  geItems: Item[];
  /** item id → wiki page holding its `{{Infobox Item}}`. */
  pageByItem: Map<number, ItemPage>;
  /** normalised title (incl. redirects) → page id. */
  pageIdByTitle: Map<string, number>;
  navboxes: Map<string, Navbox>;
  /** Clog tab → top-level section (Bosses / Raids / Clues / Minigames / Other). */
  clogSection: Map<string, string>;
  /** item id → clog tabs. */
  clogTabs: Map<number, string[]>;
  recipes: Recipe[];
  monsters: Monster[];
  sets: ItemSet[];
  skillResources: SkillResource[];
  /** Quest names (lower-case) — navboxes named after a quest mark quest items. */
  quests: Set<string>;
}

function readJson<T>(file: string): T {
  return JSON.parse(readFileSync(file, "utf8")) as T;
}

/** `|id = 1, 2` / `|id1 = 3` … → ids per page from the Infobox Item block(s). */
export function infoboxItemIds(text: string): number[] {
  const ids = new Set<number>();
  // Only the Infobox Item blocks themselves: an `id` param of a template after
  // the infobox ({{Other|id=2}}) is not an item id of this page.
  for (const block of findTemplates(text, "Infobox Item", { ignoreCase: true })) {
    for (const [key, value] of Object.entries(parseTemplateFields(block.body))) {
      if (!/^id\d*$/.test(key)) continue;
      for (const part of value.split(",")) {
        const n = Number(part.trim());
        if (Number.isInteger(n) && n > 0) ids.add(n);
      }
    }
  }
  return [...ids];
}

/** Maps clog tab names to the `==Section==` they sit under on the Collection log page. */
function loadClogSections(collectionLogPage: string): Map<string, string> {
  const out = new Map<string, string>();
  let section = "";
  for (const m of collectionLogPage.matchAll(/^(={2,3})\s*([^=]+?)\s*\1\s*$/gm)) {
    if (m[1].length === 2) section = m[2];
    else out.set(m[2].toLowerCase(), section);
  }
  return out;
}

export function loadItems(): { items: Item[]; geItems: Item[] } {
  const items = readJson<Item[]>(path.join(DATA, "items", "all-items.json"));
  // Items removed from the game keep `exchange = Yes` on their page, but nobody can trade them.
  return { items, geItems: items.filter((i) => i.isOnGrandExchange && !i.historical) };
}

/** Item pages (pages with an `{{Infobox Item}}`) and the title index, from the scraper DB. */
export async function loadItemPages(): Promise<{
  pageByItem: Map<number, ItemPage>;
  pageIdByTitle: Map<string, number>;
  collectionLogText: string;
}> {
  if (!existsSync(DB_FILE)) {
    throw new Error(`Scraper DB ${DB_FILE} not found (set DB_PATH to a dumped database.sqlite)`);
  }
  const db = createClient({ url: `file:${DB_FILE}` });
  const rows = await db.execute(
    "select id, title, text, aliases from wiki_page where namespace = 0 and text is not null",
  );
  db.close();
  const pageByItem = new Map<number, ItemPage>();
  const pageIdByTitle = new Map<string, number>();
  let collectionLogText = "";
  for (const r of rows.rows) {
    const pageId = Number(r.id);
    const title = String(r.title);
    const text = String(r.text ?? "");
    pageIdByTitle.set(normTitle(title), pageId);
    for (const alias of JSON.parse(String(r.aliases ?? "[]")) as string[]) {
      const key = normTitle(alias);
      if (!pageIdByTitle.has(key)) pageIdByTitle.set(key, pageId);
    }
    if (title === "Collection log") collectionLogText = text;
    if (!/\{\{\s*Infobox Item/i.test(text)) continue;
    const page: ItemPage = {
      pageId,
      title,
      categories: extractCategories(text),
      templates: extractTemplateNames(text),
      text,
    };
    for (const id of infoboxItemIds(text)) if (!pageByItem.has(id)) pageByItem.set(id, page);
  }
  if (pageByItem.size === 0) throw new Error(`Scraper DB ${DB_FILE} holds no item pages`);
  return { pageByItem, pageIdByTitle, collectionLogText };
}

export async function loadSources(): Promise<WikiSources> {
  const { items, geItems } = loadItems();
  const recipes = readJson<Recipe[]>(path.join(DATA, "items", "all-recipes.json"));
  const sets = readJson<ItemSet[]>(path.join(DATA, "items", "all-sets.json"));
  const monsters = readJson<Monster[]>(path.join(DATA, "monsters", "all-monsters.json"));
  const skillResources = readJson<SkillResource[]>(
    path.join(DATA, "skill-resources", "all-skill-resources.json"),
  );
  const quests = new Set(
    readJson<Array<{ name: string }>>(path.join(DATA, "quests", "all-quests.json")).map((q) =>
      q.name.toLowerCase(),
    ),
  );

  // Templates first: a missing source should fail before the slow DB scan.
  const { templates, origin } = loadTemplateSources();
  console.log(`[item-categories] template sources: ${origin}`);
  const { pageByItem, pageIdByTitle, collectionLogText } = await loadItemPages();
  const navboxes = new Map<string, Navbox>();
  for (const [name, src] of templates) {
    if (!isNavboxSource(src)) continue;
    const nb = parseNavbox(name, src);
    if (nb) navboxes.set(name, nb);
  }

  const clogFile = [
    path.join(DATA, "modules", "Collection log__data.json.lua"),
    path.join(DATA, "modules", "Collection log__data.json"),
  ].find(existsSync);
  if (!clogFile) {
    throw new Error(
      `Module:Collection log/data.json not found under ${path.join(DATA, "modules")}`,
    );
  }
  const clogTabs = new Map<number, string[]>();
  for (const e of readJson<Array<{ id: number; tabs: string[] }>>(clogFile)) {
    clogTabs.set(e.id, e.tabs);
  }

  return {
    items,
    geItems,
    pageByItem,
    pageIdByTitle,
    navboxes,
    clogSection: loadClogSections(collectionLogText),
    clogTabs,
    recipes,
    monsters,
    sets,
    skillResources,
    quests,
  };
}
