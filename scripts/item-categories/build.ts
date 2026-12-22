/**
 * Builds the GE item-category indexes from the local wiki dump.
 *
 *   npx tsx scripts/item-categories/build.ts
 *
 * Outputs (data/item-categories/, committed):
 *   item-categories.json      groups → categories → itemIds, plus `primary` (itemId → "sector/category")
 *   item-categories.app.json  compact copy vendored by prices.osrs.cloud
 * Reports (output/item-categories/, git-ignored):
 *   item-evidence.json     per item: every membership with the wiki evidence that produced it
 *   AUDIT.md               coverage, contested items, unrouted wiki structures, fallbacks
 *   audit.html             browsable/searchable version of the above
 */
import { mkdirSync, writeFileSync } from "node:fs";
import path from "node:path";

import { type ItemContext, buildContexts } from "./context";
import { renderAuditHtml } from "./report-html";
import { loadSources } from "./sources";
import { NEGATION, referenced } from "./rules";
import { FACETS, type GroupDef, SECTOR_CLOG_TABS, SECTORS, setQuestNames } from "./taxonomy";

const OUT = path.resolve(__dirname, "../../data/item-categories");
const REPORTS = path.resolve(__dirname, "../../output/item-categories");
const UNCATEGORIZED = "other/uncategorized";

export interface CategoryOut {
  id: string;
  key: string;
  label: string;
  description?: string;
  count: number;
  primaryCount: number;
  itemIds: number[];
}
export interface GroupOut {
  id: string;
  label: string;
  kind: "sector" | "facet";
  description: string;
  count: number;
  categories: CategoryOut[];
}
export interface ItemEvidence {
  id: number;
  name: string;
  page: string;
  /** Wiki file name of the inventory icon (no `File:` prefix). */
  icon: string | null;
  members: boolean | null;
  primary: string;
  memberships: Record<string, string>;
}

async function main() {
  const t0 = Date.now();
  const src = await loadSources();
  setQuestNames(src.quests);
  const ctxs = buildContexts(src);
  console.log(
    `[item-categories] ${ctxs.length} GE items, ${src.navboxes.size} navboxes, ${src.clogTabs.size} clog items`,
  );

  const evidence = new Map<number, ItemEvidence>();
  for (const c of ctxs) {
    evidence.set(c.item.id, {
      id: c.item.id,
      name: c.item.name,
      page: c.page.title,
      icon: iconOf(c.item.image),
      members: c.item.isMembers,
      primary: "",
      memberships: {},
    });
  }

  const groupsOut: GroupOut[] = [];
  const evaluate = (g: GroupDef) => {
    const cats: CategoryOut[] = g.categories.map((def) => {
      const key = `${g.id}/${def.id}`;
      const ids: number[] = [];
      for (const c of ctxs) {
        const hit = def.rule(c);
        if (hit === null) continue;
        ids.push(c.item.id);
        evidence.get(c.item.id)!.memberships[key] = hit === NEGATION ? "match" : hit;
      }
      return {
        id: def.id,
        key,
        label: def.label,
        description: def.description,
        count: ids.length,
        primaryCount: 0,
        itemIds: ids,
      };
    });
    const union = new Set(cats.flatMap((c) => c.itemIds));
    groupsOut.push({
      id: g.id,
      label: g.label,
      kind: g.kind,
      description: g.description,
      count: union.size,
      categories: cats,
    });
  };
  SECTORS.forEach(evaluate);
  FACETS.forEach(evaluate);

  // Primary = first sector category (declaration order) that matched.
  const sectorKeys = groupsOut.filter((g) => g.kind === "sector").flatMap((g) => g.categories);
  const byKey = new Map(sectorKeys.map((c) => [c.key, c]));
  const primary: Record<number, string> = {};
  const uncategorized = byKey.get(UNCATEGORIZED)!;
  for (const ev of evidence.values()) {
    const first = sectorKeys.find((c) => c.key in ev.memberships);
    ev.primary = first?.key ?? UNCATEGORIZED;
    if (!first) {
      ev.memberships[UNCATEGORIZED] = "no sector rule matched";
      uncategorized.itemIds.push(ev.id);
      uncategorized.count++;
    }
    primary[ev.id] = ev.primary;
    byKey.get(ev.primary)!.primaryCount++;
  }
  const otherGroup = groupsOut.find((g) => g.id === "other")!;
  otherGroup.count = new Set(otherGroup.categories.flatMap((c) => c.itemIds)).size;

  mkdirSync(OUT, { recursive: true });
  mkdirSync(REPORTS, { recursive: true });
  const meta = {
    generatedAt: new Date().toISOString(),
    itemCount: ctxs.length,
    sources: {
      geItems: src.geItems.length,
      navboxes: src.navboxes.size,
      collectionLogItems: src.clogTabs.size,
      recipes: src.recipes.length,
      monsters: src.monsters.length,
      skillResources: src.skillResources.length,
    },
  };
  const published = groupsOut
    .map((g) => ({ ...g, categories: g.categories.filter((c) => c.count > 0) }))
    .filter((g) => g.categories.length > 0);
  writeFileSync(
    path.join(OUT, "item-categories.json"),
    JSON.stringify({ ...meta, groups: published, primary }),
  );
  // Compact copy for the prices.osrs.cloud bundle: no counts/descriptions/primary map.
  // Primary is re-derivable: first sector category (in order) whose ids contain the item.
  writeFileSync(
    path.join(OUT, "item-categories.app.json"),
    JSON.stringify({
      generatedAt: meta.generatedAt,
      groups: published.map((g) => ({
        id: g.id,
        label: g.label,
        kind: g.kind,
        categories: g.categories.map((c) => ({
          id: c.id,
          label: c.label,
          ids: [...c.itemIds].sort((a, b) => a - b),
        })),
      })),
    }),
  );
  writeFileSync(
    path.join(REPORTS, "item-evidence.json"),
    JSON.stringify(
      [...evidence.values()].sort((a, b) => a.id - b.id),
      null,
      1,
    ),
  );

  const audit = buildAudit(groupsOut, evidence, ctxs, src.navboxes, src.clogTabs, src.quests);
  writeFileSync(path.join(REPORTS, "AUDIT.md"), audit.markdown);
  writeFileSync(
    path.join(REPORTS, "audit.html"),
    renderAuditHtml({
      meta,
      groups: groupsOut,
      evidence: [...evidence.values()],
      findings: audit.findings,
    }),
  );
  console.log(
    `[item-categories] wrote ${OUT} and ${REPORTS} in ${((Date.now() - t0) / 1000).toFixed(1)}s`,
  );
}

export interface AuditFindings {
  uncategorized: ItemEvidence[];
  fallbacks: Array<{ key: string; items: ItemEvidence[] }>;
  emptyCategories: string[];
  unroutedClogTabs: Array<{ tab: string; items: number }>;
  unusedNavboxes: Array<{ navbox: string; items: number }>;
  contested: Array<{ item: ItemEvidence; sectors: string[] }>;
}

function buildAudit(
  groups: GroupOut[],
  evidence: Map<number, ItemEvidence>,
  ctxs: ItemContext[],
  navboxes: Map<string, unknown>,
  clogTabs: Map<number, string[]>,
  quests: Set<string>,
): { markdown: string; findings: AuditFindings } {
  const all = [...evidence.values()];
  const sectors = groups.filter((g) => g.kind === "sector");
  const facets = groups.filter((g) => g.kind === "facet");

  // Navboxes read by some rule, or named after a quest (quest items rule).
  const navIsUsed = (n: string) =>
    referenced.navboxes.has(n) ||
    quests.has(n) ||
    referenced.navboxPatterns.some((re) => re.test(n));

  const tabCounts = new Map<string, number>();
  const geIds = new Set(all.map((e) => e.id));
  for (const [id, tabs] of clogTabs) {
    if (!geIds.has(id)) continue;
    for (const t of tabs) tabCounts.set(t, (tabCounts.get(t) ?? 0) + 1);
  }
  const unroutedClogTabs = [...tabCounts]
    .filter(([t]) => !SECTOR_CLOG_TABS.has(t.toLowerCase()))
    .map(([tab, items]) => ({ tab, items }))
    .sort((a, b) => b.items - a.items);

  const navCounts = new Map<string, number>();
  for (const c of ctxs)
    for (const n of c.navPaths.keys()) navCounts.set(n, (navCounts.get(n) ?? 0) + 1);
  const unusedNavboxes = [...navCounts]
    .filter(([n, k]) => !navIsUsed(n) && k >= 3)
    .map(([n, items]) => ({ navbox: displayNav(navboxes, n), items }))
    .sort((a, b) => b.items - a.items);

  // Contested = matched a specific (non-fallback) category in a sector other than its primary one.
  const sectorIds = new Set(sectors.map((s) => s.id));
  const isFallback = (k: string) => k.startsWith("other/") || /\/other-/.test(k);
  const contested = all
    .map((e) => ({
      item: e,
      sectors: Object.keys(e.memberships).filter(
        (k) => sectorIds.has(k.split("/")[0]) && !isFallback(k),
      ),
    }))
    .filter((x) => new Set(x.sectors.map((k) => k.split("/")[0])).size > 1);
  const label = new Map(sectors.map((s) => [s.id, s.label]));
  const pairCounts = new Map<string, number>();
  for (const x of contested) {
    const won = x.item.primary.split("/")[0];
    for (const lost of new Set(x.sectors.map((k) => k.split("/")[0]))) {
      if (lost === won) continue;
      const key = `${label.get(won)} ⟵ ${label.get(lost)}`;
      pairCounts.set(key, (pairCounts.get(key) ?? 0) + 1);
    }
  }

  const fallbackKeys = sectors
    .flatMap((g) => g.categories)
    .filter((c) => c.key.startsWith("other/") || c.id.startsWith("other-"))
    .map((c) => c.key);
  const fallbacks = fallbackKeys
    .map((key) => ({ key, items: all.filter((e) => e.primary === key) }))
    .filter((f) => f.items.length > 0);

  const findings: AuditFindings = {
    uncategorized: all.filter((e) => e.primary === UNCATEGORIZED),
    fallbacks,
    emptyCategories: groups.flatMap((g) =>
      g.categories.filter((c) => c.count === 0).map((c) => c.key),
    ),
    unroutedClogTabs,
    unusedNavboxes,
    contested,
  };

  const L: string[] = [];
  const pct = (n: number) => `${((n / all.length) * 100).toFixed(1)}%`;
  L.push(`# GE item categories — audit`, "");
  L.push(
    `Generated ${new Date().toISOString()} from the local wiki dump. ${all.length} Grand Exchange items.`,
    "",
  );
  L.push(
    `- Sector groups: ${sectors.length}, sector categories: ${sectors.reduce((n, g) => n + g.categories.length, 0)}`,
  );
  L.push(
    `- Facet groups: ${facets.length}, facet categories: ${facets.reduce((n, g) => n + g.categories.length, 0)}`,
  );
  L.push(
    `- Uncategorized (primary = other/uncategorized): **${findings.uncategorized.length}** (${pct(findings.uncategorized.length)})`,
  );
  L.push(
    `- Items whose primary is a fallback bucket: ${fallbacks.reduce((n, f) => n + f.items.length, 0)}`,
  );
  L.push(
    `- Items with specific matches in >1 sector (resolved by priority): ${contested.length}`,
    "",
  );

  L.push(`## Primary sectors (treemap partition)`, "");
  L.push(`| Sector | Primary items | Category (primary / total matches) |`, `|---|---:|---|`);
  for (const g of sectors) {
    const prim = g.categories.reduce((n, c) => n + c.primaryCount, 0);
    const cats = g.categories.map((c) => `${c.label} ${c.primaryCount}/${c.count}`).join(" · ");
    L.push(`| ${g.label} | ${prim} (${pct(prim)}) | ${cats} |`);
  }
  L.push("");

  L.push(`## Sector priority conflicts`, "");
  L.push(
    `Items that also matched a specific category in another sector. "A ⟵ B" = primary went to A over B. Re-order SECTORS in taxonomy.ts if a pair resolves the wrong way.`,
    "",
  );
  L.push(`| Won ⟵ also matched | Items |`, `|---|---:|`);
  for (const [k, n] of [...pairCounts].sort((a, b) => b[1] - a[1]).slice(0, 40))
    L.push(`| ${k} | ${n} |`);
  L.push("");

  L.push(`## Facet indexes`, "");
  for (const g of facets) {
    const cats = g.categories
      .filter((c) => c.count > 0)
      .map((c) => `${c.label} ${c.count}`)
      .join(" · ");
    L.push(`- **${g.label}** (${g.count} items): ${cats}`);
  }
  L.push("");

  L.push(`## Findings to review`, "");
  L.push(
    `### Empty categories (no GE items — omitted from item-categories.json)`,
    "",
    findings.emptyCategories.length
      ? findings.emptyCategories.map((k) => `- \`${k}\``).join("\n")
      : "_none_",
    "",
  );
  L.push(
    `### Collection log tabs not routed to a sector category`,
    "",
    unroutedClogTabs.length
      ? unroutedClogTabs.map((t) => `- ${t.tab} (${t.items} GE items)`).join("\n")
      : "_none_",
    "",
  );
  L.push(`### Navboxes on ≥3 GE items that no rule uses (candidate categories)`, "");
  L.push(
    unusedNavboxes.length
      ? unusedNavboxes.map((n) => `- {{${n.navbox}}} — ${n.items} items`).join("\n")
      : "_none_",
    "",
  );
  L.push("", `### Uncategorized items (${findings.uncategorized.length})`, "");
  L.push(findings.uncategorized.map((e) => `- ${e.name} (${e.id})`).join("\n") || "_none_", "");
  for (const f of fallbacks) {
    if (f.key === UNCATEGORIZED) continue;
    L.push("", `### Fallback \`${f.key}\` (${f.items.length})`, "");
    L.push(
      f.items
        .slice(0, 200)
        .map((e) => `- ${e.name} (${e.id}) — ${e.memberships[f.key]}`)
        .join("\n"),
    );
    if (f.items.length > 200) L.push(`- … ${f.items.length - 200} more (see audit.html)`);
  }
  L.push("");
  return { markdown: L.join("\n"), findings };
}

function iconOf(image: string | string[] | undefined): string | null {
  const first = Array.isArray(image) ? image[0] : image;
  const m = first ? /File:([^\]|]+)/.exec(first) : null;
  return m ? m[1].trim() : null;
}

function displayNav(navboxes: Map<string, unknown>, lower: string): string {
  for (const k of navboxes.keys()) if (k.toLowerCase() === lower) return k;
  return lower;
}

main().catch((e) => {
  console.error(`[item-categories] ${(e as Error).message}`);
  process.exit(1);
});
