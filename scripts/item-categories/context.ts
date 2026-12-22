/**
 * Per-item facts derived once from the wiki sources, then matched by the
 * taxonomy rules. Every fact remembers where it came from so the audit can
 * show *why* an item landed in a category.
 */
import { type EquipmentStats, type Item } from "../../src/types/item";
import { type ItemPage, type WikiSources } from "./sources";

export type CombatStyle = "melee" | "ranged" | "magic" | "prayer" | "none";

export interface ItemContext {
  item: Item;
  page: ItemPage;
  /** navbox name (lower-case) → group paths (lower-case, " > " joined) the item's page is linked from. */
  navPaths: Map<string, string[]>;
  /** Templates transcluded on the item's own page (lower-case). */
  templates: Set<string>;
  /** Explicit page categories (lower-case). */
  categories: Set<string>;
  clogTabs: string[];
  /** Clog tab → section (bosses / raids / clues / minigames / other), lower-case. */
  clogSections: Set<string>;
  slot: string | null;
  style: CombatStyle | null;
  /** Skills of recipes that output this item. */
  madeWith: Set<string>;
  /** Skills of recipes that consume this item. */
  usedIn: Set<string>;
  /** Skills whose resource nodes (trees, rocks, spots, stalls…) yield this item. */
  gatheredWith: Set<string>;
  droppedBy: Set<string>;
  inSet: boolean;
  isSet: boolean;
}

const RANGED_STYLES = new Set(["bow", "crossbow", "thrown", "chinchompas"]);
const MAGIC_STYLES = new Set(["staff", "powered staff", "bladed staff", "powered wand"]);

/** Combat style from equipment bonuses (weapon category first, then bonus dominance). */
export function combatStyle(es: EquipmentStats | undefined): CombatStyle | null {
  if (!es) return null;
  const cs = es.combatStyle.toLowerCase();
  const melee = Math.max(es.attackStab, es.attackSlash, es.attackCrush);
  const r = es.attackRanged;
  const g = es.attackMagic;
  if (es.slot === "weapon" || es.slot === "2h") {
    if (RANGED_STYLES.has(cs)) return "ranged";
    if (MAGIC_STYLES.has(cs)) return "magic";
    if (g > 0 && g >= melee && g >= r) return "magic";
    if (r > 0 && r > melee) return "ranged";
    return "melee";
  }
  if (es.magicDamage > 0 || (g > 0 && g >= r && g >= melee)) return "magic";
  if (es.rangedStrength > 0 || (r > 0 && r > melee)) return "ranged";
  if (es.strength > 0 || melee > 0) return "melee";
  if (es.prayer > 0) return "prayer";
  const def = es.defendStab + es.defendSlash + es.defendCrush;
  if (def > 0 && g <= 0 && r <= 0) return "melee";
  if (def > 0 || es.defendRanged > 0 || es.defendMagic > 0) return "melee";
  return "none";
}

export function buildContexts(src: WikiSources): ItemContext[] {
  // page id → navbox name → paths
  const navByPage = new Map<number, Map<string, string[]>>();
  for (const nb of src.navboxes.values()) {
    for (const g of nb.groups) {
      const p = g.path.join(" > ").toLowerCase();
      for (const link of g.links) {
        const pid = src.pageIdByTitle.get(link);
        if (pid === undefined) continue;
        let m = navByPage.get(pid);
        if (!m) navByPage.set(pid, (m = new Map()));
        const key = nb.name.toLowerCase();
        const paths = m.get(key) ?? [];
        if (!paths.includes(p)) paths.push(p);
        m.set(key, paths);
      }
    }
  }

  const madeWith = new Map<number, Set<string>>();
  const usedIn = new Map<number, Set<string>>();
  const add = (m: Map<number, Set<string>>, id: number, v: string) => {
    let s = m.get(id);
    if (!s) m.set(id, (s = new Set()));
    s.add(v);
  };
  for (const r of src.recipes) {
    const skills = r.skills.map((s) => s.name.toLowerCase()).filter((s) => s && s !== "unknown");
    for (const s of skills) {
      for (const o of r.outputs) if (o) add(madeWith, o.id, s);
      for (const i of r.inputs) if (i) add(usedIn, i.id, s);
    }
  }
  const gathered = new Map<number, Set<string>>();
  for (const res of src.skillResources) {
    for (const d of res.drops ?? []) if (d.itemId) add(gathered, d.itemId, res.skill.toLowerCase());
  }
  const droppedBy = new Map<number, Set<string>>();
  for (const mon of src.monsters) {
    for (const d of mon.drops ?? []) if (d.itemId) add(droppedBy, d.itemId, mon.name);
  }
  const setIds = new Set(src.sets.map((s) => s.id));
  const setParts = new Set(src.sets.flatMap((s) => s.componentIds));

  const out: ItemContext[] = [];
  const missing: Item[] = [];
  for (const item of src.geItems) {
    const page = src.pageByItem.get(item.id);
    if (!page) {
      missing.push(item);
      continue;
    }
    const tabs = src.clogTabs.get(item.id) ?? [];
    const sections = new Set(
      tabs.map((t) =>
        (src.clogSection.get(t.toLowerCase()) ?? clogSectionFallback(t)).toLowerCase(),
      ),
    );
    out.push({
      item,
      page,
      navPaths: navByPage.get(page.pageId) ?? new Map(),
      templates: new Set(page.templates.map((t) => t.toLowerCase())),
      categories: new Set(page.categories.map((c) => c.toLowerCase())),
      clogTabs: tabs,
      clogSections: sections,
      slot: item.equipmentStats?.slot ?? null,
      style: combatStyle(item.equipmentStats),
      madeWith: madeWith.get(item.id) ?? new Set(),
      usedIn: usedIn.get(item.id) ?? new Set(),
      gatheredWith: gathered.get(item.id) ?? new Set(),
      droppedBy: droppedBy.get(item.id) ?? new Set(),
      inSet: setParts.has(item.id),
      isSet: setIds.has(item.id),
    });
  }
  // Every GE item must be classified: a GE item without an item page means the
  // DB is older or more partial than the extractor output in data/.
  if (missing.length > 0) {
    const sample = missing.slice(0, 20).map((i) => `${i.name} (${i.id})`);
    throw new Error(
      `${missing.length} GE items have no item page in the scraper DB ` +
        `(stale or partial DB_PATH?): ${sample.join(", ")}`,
    );
  }
  return out;
}

/** Clog data tab names that are spelled differently from the Collection log page headings. */
function clogSectionFallback(tab: string): string {
  if (/treasure trail|scroll case/i.test(tab)) return "Clues";
  return "Other";
}
