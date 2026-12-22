/**
 * link-analysis.ts — Nth-link network analysis for one wiki.
 *
 * Reads output/link-analysis/<wiki>.sqlite (from extract-link-data.ts) and
 * computes, for each requested link rank, the functional "Nth link" graph and
 * its network statistics:
 *
 *   - convergence: % of articles whose chain falls into a loop
 *   - attractor cycles with basin sizes (the "philosophy" equivalents)
 *   - distance-to-cycle histogram + hop stats (the bell curve)
 *   - roads into the top attractor (entry edges with traffic)
 *   - degree centrality (in-degree = popularity) top-N
 *   - betweenness centrality top-N (bridge importance, unique paths)
 *   - dead ends: no links / too few links / unresolvable targets
 *   - component count (cycles + dead terminals) — fragmentation
 *
 * Rank keys: "strict1" (canonical game: first link skipping parenthesised
 * and italicised links), "1","2","3","5",... (raw Nth prose link), "last",
 * "random" (seeded, reproducible).
 *
 * Output: output/link-analysis/<wiki>/
 *   stats-r{key}.json, summary.json (decay across ranks),
 *   distances-r{key}.csv, indegree-r{key}.csv, attractors-r{key}.csv,
 *   graph-rstrict1.json (interactive subgraph for the lab)
 *
 * Usage:
 *   npx tsx scripts/link-analysis.ts --wiki=osrs --ranks=strict1,1,2,3,5,last,random
 */
import { createClient } from "@libsql/client";
import * as fs from "fs";
import * as path from "path";

const wikiArg = process.argv.find((a) => a.startsWith("--wiki="))?.slice(7) ?? "osrs";
const ranksArg =
  process.argv.find((a) => a.startsWith("--ranks="))?.slice(8) ?? "strict1,1,2,3,5,last,random";
const RANKS = ranksArg
  .split(",")
  .map((s) => s.trim())
  .filter(Boolean);

const ROOT = path.resolve(__dirname, "..");
const SQLITE = path.join(ROOT, "output/link-analysis", `${wikiArg}.sqlite`);
const OUT_DIR = path.join(ROOT, "output/link-analysis", wikiArg);
fs.mkdirSync(OUT_DIR, { recursive: true });

const FAMOUS: Record<string, string[]> = {
  osrs: [
    "Zulrah",
    "Rune scimitar",
    "Coins",
    "Tombs of Amascut",
    "Vorkath",
    "Partyhat",
    "Woodcutting",
    "Barrows",
    "Prayer",
  ],
  rs3: [
    "Coins",
    "Prayer",
    "Woodcutting",
    "Firemaking",
    "Dragon",
    "Members",
    "Lumbridge",
    "Varrock",
  ],
};
const famous = FAMOUS[wikiArg] ?? [];

const db = createClient({ url: `file:${SQLITE}` });

async function main() {
  const t0 = Date.now();
  const pagesRes = await db.execute("SELECT id, title FROM page ORDER BY id");
  const ids: number[] = pagesRes.rows.map((r) => Number(r.id));
  const titles = new Map<number, string>(pagesRes.rows.map((r) => [Number(r.id), String(r.title)]));
  const N = ids.length;
  const idToIdx = new Map<number, number>(ids.map((id, i) => [id, i]));
  console.log(`[${wikiArg}] corpus: ${N} pages`);

  // links by page
  const linksByPage = new Map<
    number,
    Array<{ rank: number; target: number | null; paren: boolean; italic: boolean }>
  >();
  {
    let lastRow = -1;
    for (;;) {
      const res = await db.execute({
        sql: "SELECT page_id, rank, target_id, paren, italic FROM link WHERE page_id > ? ORDER BY page_id, rank LIMIT 5000",
        args: [lastRow],
      });
      if (res.rows.length === 0) break;
      for (const r of res.rows) {
        const pid = Number(r.page_id);
        lastRow = pid;
        let arr = linksByPage.get(pid);
        if (!arr) {
          arr = [];
          linksByPage.set(pid, arr);
        }
        arr.push({
          rank: Number(r.rank),
          target: r.target_id === null ? null : Number(r.target_id),
          paren: Number(r.paren) === 1,
          italic: Number(r.italic) === 1,
        });
      }
      if (res.rows.length < 5000) break;
    }
  }
  let totalLinks = 0;
  for (const a of linksByPage.values()) totalLinks += a.length;
  const avgLinks = +(totalLinks / N).toFixed(2);
  console.log(`[${wikiArg}] links: ${totalLinks} (avg ${avgLinks}/page)`);

  // deterministic rng for the "random" rank
  function rngFor(pageId: number): number {
    let x = (pageId ^ 0x9e3779b9) >>> 0;
    x ^= x << 13;
    x >>>= 0;
    x ^= x >> 17;
    x ^= x << 5;
    x >>>= 0;
    return x / 4294967296;
  }

  type Terminal = 0 | 1 | 2 | 3; // 0 ok, 1 noLinks, 2 tooFewLinks, 3 unresolvable

  function successorsFor(rankKey: string): { succ: Int32Array; term: Uint8Array } {
    const succ = new Int32Array(N).fill(-1);
    const term = new Uint8Array(N); // 0 ok
    const nRank = /^\d+$/.test(rankKey) ? Number(rankKey) : null;
    for (let i = 0; i < N; i++) {
      const links = linksByPage.get(ids[i]);
      if (!links || links.length === 0) {
        term[i] = 1;
        continue;
      }
      let chosen: number | null = null;
      if (rankKey === "strict1") {
        const first = links.find((l) => !l.paren && !l.italic);
        chosen = first ? first.target : null;
        if (!first) {
          term[i] = 1;
          continue;
        }
      } else if (rankKey === "last") {
        chosen = links[links.length - 1].target;
      } else if (rankKey === "random") {
        chosen = links[Math.floor(rngFor(ids[i]) * links.length)].target;
      } else if (nRank !== null) {
        const at = links.find((l) => l.rank === nRank);
        if (!at) {
          term[i] = 2;
          continue;
        }
        chosen = at.target;
      } else {
        term[i] = 1;
        continue;
      }
      if (chosen === null) {
        term[i] = 3;
        continue;
      }
      const idx = idToIdx.get(chosen);
      if (idx === undefined) {
        term[i] = 3;
        continue;
      }
      succ[i] = idx;
    }
    return { succ, term };
  }

  const summary: Array<Record<string, unknown>> = [];

  for (const rankKey of RANKS) {
    const ts = Date.now();
    const { succ, term } = successorsFor(rankKey);

    // --- attractor analysis (DEAD sentinel = -2, unreachable) ---
    const attractor = new Int32Array(N).fill(-1);
    const dist = new Int32Array(N).fill(-1);
    const attractors: Array<{ nodes: number[] }> = [];
    const DEAD = -2;
    const mark = new Int32Array(N).fill(-1);
    let walkId = 0;
    for (let s = 0; s < N; s++) {
      if (mark[s] !== -1) continue;
      walkId++;
      const path: number[] = [];
      const posInPath = new Map<number, number>();
      let cur = s;
      for (;;) {
        if (mark[cur] === walkId) {
          const at = posInPath.get(cur)!;
          const a = attractors.push({ nodes: path.slice(at) }) - 1;
          for (const n of attractors[a].nodes) {
            attractor[n] = a;
            dist[n] = 0;
          }
          for (let p = at - 1; p >= 0; p--) {
            attractor[path[p]] = a;
            dist[path[p]] = at - p;
          }
          break;
        }
        if (mark[cur] !== -1) {
          const t = attractor[cur];
          const base = t === DEAD ? 0 : dist[cur];
          for (let p = path.length - 1; p >= 0; p--) {
            attractor[path[p]] = t;
            dist[path[p]] = base + (path.length - p);
          }
          break;
        }
        mark[cur] = walkId;
        posInPath.set(cur, path.length);
        path.push(cur);
        const nx = succ[cur];
        if (nx === -1) {
          for (let p = 0; p < path.length; p++) {
            attractor[path[p]] = DEAD;
            dist[path[p]] = path.length - 1 - p;
          }
          break;
        }
        if (nx === cur) {
          const a = attractors.push({ nodes: [cur] }) - 1;
          attractor[cur] = a;
          dist[cur] = 0;
          for (let p = path.length - 2; p >= 0; p--) {
            attractor[path[p]] = a;
            dist[path[p]] = path.length - 1 - p;
          }
          break;
        }
        cur = nx;
      }
    }

    // --- basins & fates ---
    const basinCount = new Map<number, number>();
    let noLinks = 0,
      tooFew = 0,
      unresolvable = 0,
      deadBasin = 0;
    for (let i = 0; i < N; i++) {
      if (term[i] === 1) noLinks++;
      else if (term[i] === 2) tooFew++;
      else if (term[i] === 3) unresolvable++;
      const a = attractor[i];
      if (a === DEAD) deadBasin++;
      else if (a !== -1) basinCount.set(a, (basinCount.get(a) ?? 0) + 1);
    }
    const ranked = [...basinCount.entries()].sort((x, y) => y[1] - x[1]);
    const cycled = ranked.reduce((acc, [, b]) => acc + b, 0);

    // --- distance histogram ---
    const dists: number[] = [];
    for (let i = 0; i < N; i++)
      if (attractor[i] !== DEAD && attractor[i] !== -1 && dist[i] >= 0) dists.push(dist[i]);
    dists.sort((a, b) => a - b);
    const histogram: Record<string, number> = {};
    for (const d of dists) histogram[String(d)] = (histogram[String(d)] ?? 0) + 1;
    const hopStats = {
      mean: +(dists.reduce((a, b) => a + b, 0) / (dists.length || 1)).toFixed(2),
      median: dists[Math.floor(dists.length / 2)] ?? null,
      p90: dists[Math.floor(dists.length * 0.9)] ?? null,
      max: dists[dists.length - 1] ?? null,
    };

    // --- degree centrality (in-degree) ---
    const inDeg = new Int32Array(N);
    for (let i = 0; i < N; i++) if (succ[i] >= 0) inDeg[succ[i]]++;
    const topInDegree = Array.from(inDeg.keys())
      .sort((a, b) => inDeg[b] - inDeg[a])
      .slice(0, 30)
      .map((i) => ({ title: titles.get(ids[i])!, inDegree: inDeg[i] }));

    // --- betweenness centrality (unique simple paths in a functional graph) ---
    const between = new Float64Array(N);
    for (let u = 0; u < N; u++) {
      if (succ[u] === -1) continue;
      const path: number[] = [];
      const seen = new Set<number>();
      let cur = u;
      while (cur !== -1 && !seen.has(cur) && path.length < 500) {
        seen.add(cur);
        path.push(cur);
        cur = succ[cur];
      }
      for (let k = 1; k < path.length; k++) {
        between[path[k]] += path.length - k - 1;
      }
    }
    const topBetweenness = Array.from(between.keys())
      .sort((a, b) => between[b] - between[a])
      .slice(0, 30)
      .map((i) => ({ title: titles.get(ids[i])!, betweenness: Math.round(between[i]) }));

    // --- roads into the top attractor ---
    const topA = ranked[0];
    const roads: Array<{ from: string; into: string; count: number }> = [];
    if (topA) {
      const cycleSet = new Set(attractors[topA[0]].nodes);
      const roadCount = new Map<string, number>();
      for (let i = 0; i < N; i++) {
        const t = succ[i];
        if (t >= 0 && cycleSet.has(t) && !cycleSet.has(i) && attractor[i] === topA[0]) {
          const k = i + "->" + t;
          roadCount.set(k, (roadCount.get(k) ?? 0) + 1);
        }
      }
      for (const [k, c] of [...roadCount.entries()].sort((x, y) => y[1] - x[1]).slice(0, 12)) {
        const [f, t] = k.split("->");
        roads.push({ from: titles.get(ids[+f])!, into: titles.get(ids[+t])!, count: c });
      }
    }

    const cycles = ranked.map(([a, b]) => ({
      cycle: attractors[a].nodes.map((n) => titles.get(ids[n])!),
      basin: b,
      pct: +((100 * b) / N).toFixed(2),
    }));

    const stats = {
      wiki: wikiArg,
      rank: rankKey,
      nodes: N,
      avgLinksPerPage: avgLinks,
      converge: {
        articles: cycled,
        pct: +((100 * cycled) / N).toFixed(2),
        deadEnd: deadBasin,
        deadEndPct: +((100 * deadBasin) / N).toFixed(2),
        noLinks,
        tooFewLinks: tooFew,
        unresolvable,
      },
      hopStats,
      histogram,
      components: ranked.length + (deadBasin > 0 ? 1 : 0),
      cycleCount: ranked.length,
      largestCycle: cycles[0]
        ? { members: cycles[0].cycle, size: cycles[0].cycle.length, basin: cycles[0].basin }
        : null,
      topAttractors: cycles.slice(0, 20),
      roadsToTopAttractor: roads,
      topInDegree,
      topBetweenness,
    };
    const key = rankKey.replace(/[^a-z0-9]+/gi, "");
    fs.writeFileSync(path.join(OUT_DIR, `stats-r${key}.json`), JSON.stringify(stats, null, 1));

    // CSVs
    const distLines = ["page_id,title,attractor,distance,fate"];
    for (let i = 0; i < N; i++) {
      const fate =
        attractor[i] === DEAD
          ? "dead-end"
          : attractor[i] === -1
            ? "unvisited"
            : term[i] === 2
              ? "too-few-links"
              : "cycle";
      const attr =
        attractor[i] >= 0 && attractors[attractor[i]]
          ? attractors[attractor[i]].nodes.map((n) => titles.get(ids[n])).join("|")
          : "";
      distLines.push(
        `${ids[i]},"${titles.get(ids[i])!.replace(/"/g, '""')}","${attr}",${dist[i]},${fate}`,
      );
    }
    fs.writeFileSync(path.join(OUT_DIR, `distances-r${key}.csv`), distLines.join("\n"));

    fs.writeFileSync(
      path.join(OUT_DIR, `indegree-r${key}.csv`),
      "title,in_degree\n" +
        topInDegree
          .concat()
          .map((r) => `"${r.title}",${r.inDegree}`)
          .join("\n") +
        "\n" +
        Array.from(inDeg.keys())
          .filter((i) => inDeg[i] > 0)
          .sort((a, b) => inDeg[b] - inDeg[a])
          .slice(30)
          .map((i) => `"${titles.get(ids[i])!.replace(/"/g, '""')}",${inDeg[i]}`)
          .join("\n"),
    );

    fs.writeFileSync(
      path.join(OUT_DIR, `attractors-r${key}.csv`),
      "cycle,basin,pct\n" +
        cycles.map((c) => `"${c.cycle.join(" -> ")}",${c.basin},${c.pct}`).join("\n"),
    );

    summary.push({
      rank: rankKey,
      convergePct: stats.converge.pct,
      deadEndPct: stats.converge.deadEndPct,
      tooFewLinks: tooFew,
      components: stats.components,
      cycleCount: stats.cycleCount,
      largestCycleSize: stats.largestCycle?.size ?? 0,
      meanHops: hopStats.mean,
      medianHops: hopStats.median,
      maxHops: hopStats.max,
      topAttractor: cycles[0]?.cycle ?? null,
      topAttractorPct: cycles[0]?.pct ?? 0,
    });
    console.log(
      `[${wikiArg}] rank=${rankKey}: converge ${stats.converge.pct}%, top attractor ${cycles[0]?.pct ?? 0}%, components ${stats.components} (${((Date.now() - ts) / 1000).toFixed(1)}s)`,
    );

    // interactive graph for strict1
    if (rankKey === "strict1") {
      fs.writeFileSync(
        path.join(OUT_DIR, "graph-rstrict1.json"),
        JSON.stringify(
          buildGraph(succ, inDeg, attractor, attractors, ranked, idToIdx, ids, titles),
        ),
      );
    }
  }

  fs.writeFileSync(
    path.join(OUT_DIR, "summary.json"),
    JSON.stringify(
      {
        wiki: wikiArg,
        avgLinksPerPage: avgLinks,
        generatedAt: new Date().toISOString(),
        ranks: summary,
      },
      null,
      1,
    ),
  );
  console.log(
    `[${wikiArg}] all ranks done in ${Math.round((Date.now() - t0) / 1000)}s → ${OUT_DIR}`,
  );
}

function buildGraph(
  succ: Int32Array,
  inDeg: Int32Array,
  attractor: Int32Array,
  attractors: Array<{ nodes: number[] }>,
  ranked: Array<[number, number]>,
  _idToIdx: Map<number, number>,
  ids: number[],
  titles: Map<number, string>,
) {
  // flow: chains through each node
  const N = ids.length;
  const flow = new Int32Array(N);
  for (let i = 0; i < N; i++) {
    if (attractor[i] < 0) continue;
    let cur = i;
    const seen = new Set<number>();
    while (cur >= 0 && !seen.has(cur) && seen.size < 100) {
      seen.add(cur);
      flow[cur]++;
      cur = succ[cur];
    }
  }
  const preds = new Map<number, number[]>();
  for (let i = 0; i < N; i++)
    if (succ[i] >= 0) {
      if (!preds.has(succ[i])) preds.set(succ[i], []);
      preds.get(succ[i])!.push(i);
    }
  const topPreds = (idx: number, k: number) =>
    (preds.get(idx) ?? [])
      .slice()
      .sort((a, b) => inDeg[b] - inDeg[a])
      .slice(0, k);

  // --- clusters: top-3 loops + minor loop (rank 4) ---
  const clusterAttractors = ranked.slice(0, 4);
  const include = new Set<number>();
  const groupOf = new Map<number, number>();
  clusterAttractors.forEach(([a], li) => {
    for (const n of attractors[a].nodes) {
      include.add(n);
      groupOf.set(n, li);
    }
  });

  // depth-limited BFS on predecessors, per cluster, bigger budget
  const DEPTH_CAPS = [
    [1e9, 24, 18, 12],
    [1e9, 24, 18, 12],
    [1e9, 14, 10, 6],
    [1e9, 8, 5, 0],
  ];
  clusterAttractors.forEach(([a], li) => {
    let frontier = [...attractors[a].nodes];
    for (let depth = 1; depth <= 3; depth++) {
      const cap = DEPTH_CAPS[li][depth] ?? 0;
      if (!cap) break;
      const candidates: number[] = [];
      for (const f of frontier) {
        for (const p of preds.get(f) ?? []) {
          if (!include.has(p) && inDeg[p] >= 6) candidates.push(p);
        }
      }
      const uniq = [...new Set(candidates)].sort((x, y) => inDeg[y] - inDeg[x]).slice(0, cap);
      for (const p of uniq) {
        include.add(p);
        groupOf.set(p, li);
      }
      frontier = uniq;
    }
  });

  // famous chains appended (whole path until an included node / death)
  const famousFound: string[] = [];
  for (const f of famous) {
    let fIdx = -1;
    for (let i = 0; i < N; i++)
      if (titles.get(ids[i]) === f) {
        fIdx = i;
        break;
      }
    if (fIdx === -1) continue;
    const path: number[] = [];
    const seen = new Set<number>();
    let cur = fIdx;
    while (cur >= 0 && !seen.has(cur) && path.length < 20) {
      seen.add(cur);
      path.push(cur);
      if (include.has(cur)) break;
      cur = succ[cur];
    }
    if (path.length && (include.has(path[path.length - 1]) || succ[path[path.length - 1]] === -1)) {
      for (const p of path)
        if (!include.has(p)) {
          include.add(p);
          groupOf.set(p, groupOf.get(path[path.length - 1]) ?? 0);
        }
      famousFound.push(f);
    }
  }

  const cycSet = new Set<number>();
  clusterAttractors.forEach(([a]) => {
    for (const n of attractors[a].nodes) cycSet.add(n);
  });

  // --- radial tree layout (deterministic, computed at analysis time) ---
  // parent = successor within the same cluster; roots = cycle members (or
  // dead terminals). Children inherit the parent's angular wedge, so every
  // branch fans out from its attachment point — no cross-region spaghetti.
  const W = 1200,
    H = 760;
  const ANCHORS = [
    { x: 330, y: 350, core: 92, max: 262 },
    { x: 895, y: 315, core: 86, max: 248 },
    { x: 620, y: 645, core: 72, max: 214 },
    { x: 1102, y: 660, core: 44, max: 138 },
    { x: 105, y: 665, core: 40, max: 128 },
  ];
  const childrenOf = new Map<number, number[]>();
  const rootsByCluster: Array<number[]> = [[], [], [], [], []];
  for (const v of include) {
    const s = succ[v];
    const sameCluster = s >= 0 && include.has(s) && groupOf.get(s) === groupOf.get(v);
    if (s < 0 || !sameCluster || cycSet.has(v)) {
      rootsByCluster[groupOf.get(v) ?? 0].push(v);
    } else {
      if (!childrenOf.has(s)) childrenOf.set(s, []);
      childrenOf.get(s)!.push(v);
    }
  }
  // dead-chain nodes (not in any attractor cluster) form cluster 4
  for (const v of include) {
    if (!groupOf.has(v)) groupOf.set(v, 4);
  }
  for (const v of [...include]) {
    if ((groupOf.get(v) ?? 0) === 4) {
      const s = succ[v];
      const sameCluster = s >= 0 && include.has(s) && groupOf.get(s) === 4 && !cycSet.has(v);
      if (s < 0 || !sameCluster) rootsByCluster[4].push(v);
      else {
        if (!childrenOf.has(s)) childrenOf.set(s, []);
        childrenOf.get(s)!.push(v);
        if (rootsByCluster[4].includes(s) && succ[v] === s) {
          /* keep */
        }
      }
    }
  }

  const subtree = new Map<number, number>();
  function sizeOf(v: number): number {
    if (subtree.has(v)) return subtree.get(v)!;
    subtree.set(v, 1); // guard against cycles
    let s = 1;
    for (const c of childrenOf.get(v) ?? []) s += sizeOf(c);
    subtree.set(v, s);
    return s;
  }

  const pos = new Map<number, { x: number; y: number }>();
  const depthOf = new Map<number, number>();
  for (let gi = 0; gi <= 4; gi++) {
    const anchor = ANCHORS[gi];
    const roots = rootsByCluster[gi].filter((v) => include.has(v));
    if (!roots.length) continue;
    roots.sort((a, b) => sizeOf(b) - sizeOf(a));
    const total = roots.reduce((acc, r) => acc + sizeOf(r), 0);
    // max depth in this cluster
    let maxDepth = 0;
    const stack: Array<[number, number]> = roots.map((r) => [r, 0]);
    while (stack.length) {
      const [v, d] = stack.pop()!;
      maxDepth = Math.max(maxDepth, d);
      for (const c of childrenOf.get(v) ?? []) stack.push([c, d + 1]);
    }
    const gap = maxDepth > 0 ? (anchor.max - anchor.core) / maxDepth : 0;
    roots.forEach((r) => {
      pos.set(r, { x: anchor.x, y: anchor.y });
      depthOf.set(r, 0);
    });
    function place(v: number, angle: number, wedge: number, depth: number) {
      const kids = (childrenOf.get(v) ?? []).slice().sort((a, b) => sizeOf(b) - sizeOf(a));
      if (!kids.length) return;
      const vSize = sizeOf(v);
      let offset = 0;
      const rad = anchor.core + depth * gap;
      for (const c of kids) {
        const cSize = sizeOf(c);
        const w = wedge * (cSize / (vSize - 1 || 1));
        const a = angle - wedge / 2 + offset + w / 2;
        offset += w;
        const cr = anchor.core + (depth + 1) * gap;
        pos.set(c, { x: anchor.x + Math.cos(a) * cr, y: anchor.y + Math.sin(a) * cr * 0.92 });
        depthOf.set(c, depth + 1);
        place(c, a, w, depth + 1);
      }
      void rad;
    }
    let angle = -Math.PI / 2;
    for (const r of roots) {
      const w = Math.PI * 2 * (sizeOf(r) / total);
      const a = angle + w / 2;
      if (!cycSet.has(r)) {
        // dead-chain root: place on its own small ring
        pos.set(r, { x: anchor.x, y: anchor.y });
      } else if (roots.length > 1) {
        pos.set(r, {
          x: anchor.x + Math.cos(a) * anchor.core,
          y: anchor.y + Math.sin(a) * anchor.core * 0.92,
        });
      }
      place(r, a, w, 0);
      angle += w;
    }
  }

  const arr = [...include];
  const idOf = new Map(arr.map((v, i) => [v, i]));
  const gNodes = arr.map((v, i) => {
    const p = pos.get(v) ?? { x: ANCHORS[0].x, y: ANCHORS[0].y };
    return {
      id: i,
      title: titles.get(ids[v])!,
      inDeg: inDeg[v],
      flow: flow[v],
      isCycle: cycSet.has(v),
      group: groupOf.get(v) ?? 0,
      famous: famousFound.includes(titles.get(ids[v])!),
      deadEnd: succ[v] === -1,
      target: null as string | null,
      x: Math.round(Math.max(24, Math.min(W - 24, p.x)) * 10) / 10,
      y: Math.round(Math.max(24, Math.min(H - 24, p.y)) * 10) / 10,
    };
  });
  const gEdges: Array<{ source: number; target: number }> = [];
  const ek = new Set<string>();
  for (const v of arr) {
    if (succ[v] < 0) continue;
    const t = idOf.get(succ[v]);
    if (t === undefined) continue;
    const s = idOf.get(v)!;
    const k = s + "-" + t;
    if (ek.has(k)) continue;
    ek.add(k);
    gEdges.push({ source: s, target: t });
  }
  for (const e of gEdges) gNodes[e.source].target = gNodes[e.target].title;

  const loops = clusterAttractors.map(([a, b]) => ({
    cycle: attractors[a].nodes.map((n) => titles.get(ids[n])!),
    basin: b,
    pct: +((100 * b) / ids.length).toFixed(1),
    minor: false,
  }));
  return { nodes: gNodes, edges: gEdges, loops, mainspace: ids.length };
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
