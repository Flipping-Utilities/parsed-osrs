/**
 * link-lab-server.ts — local interactive dashboard server for the
 * first-link analysis (OSRS + RS3). Zero dependencies beyond the repo's
 * @libsql/client.
 *
 * Serves scripts/link-lab-dashboard.html plus a small JSON API over the
 * analysis outputs (output/link-analysis/) and the per-wiki link datasets
 * (output/link-analysis/<wiki>.sqlite):
 *
 *   GET /                     dashboard
 *   GET /api/summary?wiki=    decay summary across ranks
 *   GET /api/stats?wiki=&rank= stats for one rank
 *   GET /api/graph?wiki=      interactive loop-graph dataset (strict-1st)
 *   GET /api/chain?wiki=&rank=&title=   walk one article's chain live
 *   GET /api/random?wiki=&rank=         random article + its chain
 *   GET /api/search?wiki=&q=  title autocomplete
 *   GET /api/export?wiki=&rank=&what=distances|indegree|attractors  CSV
 *
 * Usage:
 *   npx tsx scripts/link-lab-server.ts            # http://localhost:8787
 *   PORT=9000 npx tsx scripts/link-lab-server.ts
 */
import { createClient } from "@libsql/client";
import * as fs from "fs";
import * as http from "http";
import * as path from "path";

const ROOT = path.resolve(__dirname, "..");
const OUT = path.join(ROOT, "output/link-analysis");
const DASHBOARD = path.join(__dirname, "link-lab-dashboard.html");
const PORT = Number(process.env.PORT ?? 8787);

type LinkRow = { rank: number; target: number | null; paren: boolean; italic: boolean };
interface WikiData {
  titles: Map<number, string>;
  titleToId: Map<string, number>;
  linksByPage: Map<number, LinkRow[]>;
}
const wikiCache = new Map<string, WikiData>();
const succCache = new Map<string, Int32Array>(); // `${wiki}:${rank}` → successor over page ids map

function sqlitePath(wiki: string): string {
  return path.join(OUT, `${wiki}.sqlite`);
}

async function loadWiki(wiki: string): Promise<WikiData> {
  const hit = wikiCache.get(wiki);
  if (hit) return hit;
  const db = createClient({ url: `file:${sqlitePath(wiki)}` });
  const titles = new Map<number, string>();
  const titleToId = new Map<string, number>();
  for (;;) {
    const res = await db.execute(
      "SELECT id, title FROM page ORDER BY id LIMIT 5000 OFFSET " + titles.size,
    );
    if (res.rows.length === 0) break;
    for (const r of res.rows) {
      titles.set(Number(r.id), String(r.title));
      titleToId.set(String(r.title), Number(r.id));
    }
    if (res.rows.length < 5000) break;
  }
  const linksByPage = new Map<number, LinkRow[]>();
  for (;;) {
    const res = await db.execute(
      "SELECT page_id, rank, target_id, paren, italic FROM link ORDER BY page_id, rank LIMIT 8000 OFFSET " +
        countRows(linksByPage),
    );
    if (res.rows.length === 0) break;
    for (const r of res.rows) {
      const pid = Number(r.page_id);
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
    if (res.rows.length < 8000) break;
  }
  const data = { titles, titleToId, linksByPage };
  wikiCache.set(wiki, data);
  return data;
}
function countRows(m: Map<number, LinkRow[]>): number {
  let n = 0;
  for (const a of m.values()) n += a.length;
  return n;
}

/** successor map over page ids for a rank key */
async function successorsFor(wiki: string, rank: string): Promise<Int32Array> {
  const cacheKey = `${wiki}:${rank}`;
  const hit = succCache.get(cacheKey);
  if (hit) return hit;
  const { linksByPage } = await loadWiki(wiki);
  const succ = new Int32Array(); // placeholder replaced below
  const map = new Map<number, number>(); // pageId -> targetId or -1
  const nRank = /^\d+$/.test(rank) ? Number(rank) : null;
  for (const [pid, links] of linksByPage) {
    let target = -1;
    if (rank === "strict1") {
      const first = links.find((l) => !l.paren && !l.italic);
      if (first && first.target !== null) target = first.target;
    } else if (rank === "last") {
      const t = links[links.length - 1].target;
      if (t !== null) target = t;
    } else if (rank === "random") {
      let x = (pid ^ 0x9e3779b9) >>> 0;
      x ^= x << 13;
      x >>>= 0;
      x ^= x >> 17;
      x ^= x << 5;
      x >>>= 0;
      const t = links[Math.floor((x / 4294967296) * links.length)].target;
      if (t !== null) target = t;
    } else if (nRank !== null) {
      const at = links.find((l) => l.rank === nRank);
      if (at && at.target !== null) target = at.target;
    }
    map.set(pid, target);
  }
  void succ;
  // encode as Int32Array indexed by sorted page ids for cheap reuse
  const ids = [...map.keys()].sort((a, b) => a - b);
  const arr = new Int32Array(ids.length);
  const idIndex = new Map<number, number>(ids.map((id, i) => [id, i]));
  for (let i = 0; i < ids.length; i++) arr[i] = map.get(ids[i])!;
  (successorsFor as any).__index = (successorsFor as any).__index ?? {};
  (successorsFor as any).__index[cacheKey] = { ids, idIndex, arr };
  succCache.set(cacheKey, arr);
  return arr;
}
function succIndex(wiki: string, rank: string) {
  return (successorsFor as any).__index?.[`${wiki}:${rank}`];
}

function json(res: http.ServerResponse, code: number, body: unknown) {
  const data = JSON.stringify(body);
  res.writeHead(code, { "Content-Type": "application/json; charset=utf-8" });
  res.end(data);
}
function readSafe(p: string): string | null {
  try {
    return fs.readFileSync(p, "utf8");
  } catch {
    return null;
  }
}

async function handleChain(wiki: string, rank: string, title: string) {
  const data = await loadWiki(wiki);
  await successorsFor(wiki, rank);
  const idxInfo = succIndex(wiki, rank);
  if (!idxInfo) throw new Error("failed to build successor map");
  const startId =
    data.titleToId.get(title) ?? data.titleToId.get(title.charAt(0).toUpperCase() + title.slice(1));
  if (startId === undefined) throw new Error(`article not found: ${title}`);
  const chain: string[] = [];
  const seen = new Set<number>();
  let cur = startId;
  let hops = 0;
  let fate = "";
  let reason = "";
  let cycleSize = 0;
  while (cur !== -1 && !seen.has(cur) && chain.length < 120) {
    seen.add(cur);
    chain.push(data.titles.get(cur)!);
    hops = chain.length - 1;
    const i = idxInfo.idIndex.get(cur);
    const nxt = i === undefined ? -1 : idxInfo.arr[i];
    if (nxt === -1 || nxt === undefined) {
      const links = data.linksByPage.get(cur) ?? [];
      fate = "dead";
      if (rank === "strict1" && !links.some((l) => !l.paren && !l.italic))
        reason = "no eligible first link";
      else if (/^\d+$/.test(rank) && !links.some((l) => l.rank === Number(rank)))
        reason = `page has only ${links.length} prose links`;
      else reason = links.length ? "target unresolvable (redlink)" : "page has no prose links";
      cur = -1; // don't let the cycle check below override the dead fate
      break;
    }
    cur = nxt;
  }
  if (cur !== -1 && seen.has(cur)) {
    fate = "cycle";
    const firstIdx = chain.indexOf(data.titles.get(cur)!);
    cycleSize = chain.length - firstIdx;
  }
  if (!fate) {
    fate = "cycle";
    cycleSize = 1;
  }
  return { title, rank, chain, hops, fate, reason, cycleSize };
}

// ---------------------------------------------------------------------------
// live graph computation for any rank — attractor detection, BFS node
// selection, radial tree layout, collision resolution
// ---------------------------------------------------------------------------
async function computeGraph(wiki: string, rank: string, detail: number) {
  const data = await loadWiki(wiki);
  await successorsFor(wiki, rank);
  const idx = (successorsFor as any).__index?.[`${wiki}:${rank}`];
  if (!idx) throw new Error(`no successor map for ${wiki}:${rank}`);
  const ids = idx.ids as number[];
  const idIndex = idx.idIndex as Map<number, number>;
  const rawSucc = idx.arr as Int32Array;
  const N = ids.length;
  const title = (i: number) => data.titles.get(ids[i]) ?? "?";

  // convert: rawSucc[i] is a page ID → succ[i] must be an INDEX (or -1)
  const succ = new Int32Array(N).fill(-1);
  for (let i = 0; i < N; i++) {
    const targetPid = rawSucc[i];
    if (targetPid > 0) {
      const ti = idIndex.get(targetPid);
      if (ti !== undefined) succ[i] = ti;
    }
  }

  // --- attractor analysis (functional graph) ---
  const attractor = new Int32Array(N).fill(-1);
  const attractors: Array<{ nodes: number[] }> = [];
  const DEAD = -2;
  const mark = new Int32Array(N).fill(-1);
  let walkId = 0;
  for (let s = 0; s < N; s++) {
    if (mark[s] !== -1) continue;
    walkId++;
    const path: number[] = [],
      posInPath = new Map<number, number>();
    let cur = s;
    for (;;) {
      if (mark[cur] === walkId) {
        const at = posInPath.get(cur)!;
        const a = attractors.push({ nodes: path.slice(at) }) - 1;
        for (const n of attractors[a].nodes) {
          attractor[n] = a;
        }
        for (let p = at - 1; p >= 0; p--) attractor[path[p]] = a;
        break;
      }
      if (mark[cur] !== -1) {
        const t = attractor[cur];
        for (let p = path.length - 1; p >= 0; p--) attractor[path[p]] = t;
        break;
      }
      mark[cur] = walkId;
      posInPath.set(cur, path.length);
      path.push(cur);
      const nx = succ[cur];
      if (nx === -1) {
        for (let p = 0; p < path.length; p++) attractor[path[p]] = DEAD;
        break;
      }
      if (nx === cur) {
        const a = attractors.push({ nodes: [cur] }) - 1;
        attractor[cur] = a;
        for (let p = path.length - 2; p >= 0; p--) attractor[path[p]] = a;
        break;
      }
      cur = nx;
    }
  }
  // basin sizes
  const basin = new Map<number, number>();
  for (let i = 0; i < N; i++) {
    const a = attractor[i];
    if (a >= 0) basin.set(a, (basin.get(a) ?? 0) + 1);
  }
  const ranked = [...basin.entries()].sort((x, y) => y[1] - x[1]);
  const nLoops = Math.min(4, ranked.length); // top 4 loops
  const clusterAttractors = ranked.slice(0, nLoops);

  // in-degree + predecessors
  const inDeg = new Int32Array(N);
  const preds = new Map<number, number[]>();
  for (let i = 0; i < N; i++)
    if (succ[i] >= 0) {
      inDeg[succ[i]]++;
      if (!preds.has(succ[i])) preds.set(succ[i], []);
      preds.get(succ[i])!.push(i);
    }

  // --- node selection: BFS from each loop's cycle members ---
  const include = new Set<number>();
  const groupOf = new Map<number, number>();
  clusterAttractors.forEach(([a], li) => {
    for (const n of attractors[a].nodes) {
      include.add(n);
      groupOf.set(n, li);
    }
  });
  const cycSet = new Set<number>();
  clusterAttractors.forEach(([a]) => {
    for (const n of attractors[a].nodes) cycSet.add(n);
  });

  // detail controls: 1=sparse, 2=default, 3=dense, 4=all
  const depthMax = [2, 3, 5, 8][detail - 1];
  const budgets = [
    [1e9, 10, 6], // detail 1
    [1e9, 20, 14, 10, 8], // detail 2
    [1e9, 30, 24, 18, 14, 10, 8, 6], // detail 3
    [1e9, 40, 34, 28, 22, 18, 14, 12, 10], // detail 4
  ][detail - 1];
  const perLoopCap = [40, 80, 150, 500][detail - 1];

  clusterAttractors.forEach(([a], li) => {
    let frontier = [...attractors[a].nodes];
    let clusterCount = frontier.length;
    for (let depth = 1; depth <= depthMax; depth++) {
      const cap = Math.min(budgets[depth] ?? 0, perLoopCap - clusterCount);
      if (cap <= 0) break;
      const candidates: number[] = [];
      for (const f of frontier)
        for (const p of preds.get(f) ?? []) if (!include.has(p)) candidates.push(p);
      const uniq = [...new Set(candidates)].sort((x, y) => inDeg[y] - inDeg[x]).slice(0, cap);
      for (const p of uniq) {
        include.add(p);
        groupOf.set(p, li);
        clusterCount++;
      }
      frontier = uniq;
    }
  });

  // famous chains (Prayer etc.)
  const FAMOUS =
    wiki === "rs3"
      ? [
          "Coins",
          "Prayer",
          "Woodcutting",
          "Firemaking",
          "Dragon",
          "Members",
          "Lumbridge",
          "Varrock",
        ]
      : [
          "Zulrah",
          "Rune scimitar",
          "Coins",
          "Tombs of Amascut",
          "Vorkath",
          "Partyhat",
          "Woodcutting",
          "Barrows",
          "Prayer",
        ];
  const famousSet = new Set<string>();
  for (const f of FAMOUS) {
    const id = data.titleToId.get(f);
    if (id === undefined) continue;
    const idxStart = idIndex.get(id);
    if (idxStart === undefined) continue;
    const path: number[] = [];
    const seen = new Set<number>();
    let cur = idxStart;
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
      famousSet.add(f);
    }
  }

  // --- dead-branch detection: nodes whose chain ends without a cycle ---
  // assign to cluster 4 BEFORE layout so they get their own region
  {
    const terminalNoCycle = new Set<number>();
    for (const v of include) {
      if (attractor[v] === DEAD || succ[v] === -1) terminalNoCycle.add(v);
    }
    // propagate backwards: any included node whose chain leads to a terminal
    const deadSet = new Set(terminalNoCycle);
    const stack = [...terminalNoCycle];
    while (stack.length) {
      const cur = stack.pop()!;
      for (const p of preds.get(cur) ?? []) {
        if (include.has(p) && !deadSet.has(p)) {
          deadSet.add(p);
          stack.push(p);
        }
      }
    }
    for (const v of deadSet) {
      if (!cycSet.has(v)) groupOf.set(v, 4);
    }
  }

  // --- radial tree layout + collision resolution ---
  const W = 1600,
    H = 1000;
  const wikiOrigin = wiki === "rs3" ? "https://runescape.wiki" : "https://oldschool.runescape.wiki";
  const wikiUrl = (t: string) => `${wikiOrigin}/w/${encodeURIComponent(t.replace(/ /g, "_"))}`;
  // spread anchors more for detail 4 (many more nodes)
  const detailSpread = detail >= 4 ? 1.05 : 1.0;
  const ANCHORS = [
    { x: 430, y: 430, core: 100, max: 280 },
    { x: 1150, y: 390, core: 94, max: 265 },
    { x: 800, y: 830, core: 80, max: 230 },
    { x: 1400, y: 830, core: 50, max: 145 },
    { x: 200, y: 850, core: 45, max: 135 },
  ];
  const childrenOf = new Map<number, number[]>();
  const rootsByCluster: Array<number[]> = [[], [], [], [], []];
  for (const v of include) {
    const s = succ[v];
    const same = s >= 0 && include.has(s) && groupOf.get(s) === groupOf.get(v);
    if (s < 0 || !same || cycSet.has(v)) rootsByCluster[Math.min(groupOf.get(v) ?? 0, 4)].push(v);
    else {
      if (!childrenOf.has(s)) childrenOf.set(s, []);
      childrenOf.get(s)!.push(v);
    }
  }
  const subtree = new Map<number, number>();
  function sz(v: number): number {
    if (subtree.has(v)) return subtree.get(v)!;
    subtree.set(v, 1);
    let s2 = 1;
    for (const c of childrenOf.get(v) ?? []) s2 += sz(c);
    subtree.set(v, s2);
    return s2;
  }
  const px = new Float64Array(N),
    py = new Float64Array(N);
  const homeX = new Float64Array(N),
    homeY = new Float64Array(N); // target positions
  for (let gi = 0; gi <= 4; gi++) {
    const anchor = ANCHORS[gi];
    const roots = rootsByCluster[gi].filter((v) => include.has(v));
    if (!roots.length) continue;
    roots.sort((a, b) => sz(b) - sz(a));
    const total = roots.reduce((acc, r) => acc + sz(r), 0);
    let maxDepth = 0;
    const st: Array<[number, number]> = roots.map((r) => [r, 0]);
    while (st.length) {
      const [v, d] = st.pop()!;
      maxDepth = Math.max(maxDepth, d);
      for (const c of childrenOf.get(v) ?? []) st.push([c, d + 1]);
    }
    const gap = maxDepth > 0 ? (anchor.max - anchor.core) / maxDepth : 0;
    let angle = -Math.PI / 2;
    for (const r of roots) {
      const w = Math.PI * 2 * (sz(r) / total);
      const a = angle + w / 2;
      if (roots.length > 1) {
        px[r] = anchor.x + Math.cos(a) * anchor.core;
        py[r] = anchor.y + Math.sin(a) * anchor.core * 0.92;
      } else {
        px[r] = anchor.x;
        py[r] = anchor.y;
      }
      homeX[r] = px[r];
      homeY[r] = py[r];
      // children
      const kids = (childrenOf.get(r) ?? []).slice().sort((x, y) => sz(y) - sz(x));
      let off = 0;
      const rSize = sz(r);
      for (const c of kids) {
        const cS = sz(c);
        const cw = w * (cS / Math.max(1, rSize - 1));
        const ca = a - w / 2 + off + cw / 2;
        off += cw;
        const cr = anchor.core + gap;
        px[c] = anchor.x + Math.cos(ca) * cr;
        py[c] = anchor.y + Math.sin(ca) * cr * 0.92;
        homeX[c] = px[c];
        homeY[c] = py[c];
        // recurse
        const st2: Array<[number, number, number, number]> = [[c, ca, cw, 1]];
        while (st2.length) {
          const [v, va, vw, vd] = st2.pop()!;
          const vk = (childrenOf.get(v) ?? []).slice().sort((x, y) => sz(y) - sz(x));
          let vo = 0;
          const vs = sz(v);
          for (const ck of vk) {
            const cs = sz(ck);
            const kw = vw * (cs / Math.max(1, vs - 1));
            const ka = va - vw / 2 + vo + kw / 2;
            vo += kw;
            const kr = anchor.core + (vd + 1) * gap;
            px[ck] = anchor.x + Math.cos(ka) * kr;
            py[ck] = anchor.y + Math.sin(ka) * kr * 0.92;
            homeX[ck] = px[ck];
            homeY[ck] = py[ck];
            st2.push([ck, ka, kw, vd + 1]);
          }
        }
      }
      angle += w;
    }
  }

  // --- collision resolution: repulsion from neighbours + spring to home ---
  {
    const inc = [...include];
    const isAnchorNode = (v: number) => cycSet.has(v);
    const minSep = new Float64Array(N);
    for (const v of inc)
      minSep[v] = isAnchorNode(v) ? 30 : Math.max(14, 4 + 2.3 * Math.sqrt(inDeg[v]));
    for (let iter = 0; iter < 300; iter++) {
      let moved = 0;
      for (let i = 0; i < inc.length; i++) {
        const a = inc[i];
        if (isAnchorNode(a)) continue;
        let fx = 0,
          fy = 0;
        for (let j = 0; j < inc.length; j++) {
          if (i === j) continue;
          const b = inc[j];
          const dx = px[a] - px[b],
            dy = py[a] - py[b];
          const d2 = dx * dx + dy * dy;
          const minD = minSep[a] + minSep[b];
          if (d2 < minD * minD && d2 > 0.01) {
            const d = Math.sqrt(d2);
            const f = ((minD - d) / d) * 0.5;
            fx += dx * f;
            fy += dy * f;
          }
        }
        // spring to home
        fx += (homeX[a] - px[a]) * 0.08;
        fy += (homeY[a] - py[a]) * 0.08;
        // soft boundary: push back inward as nodes approach the edge
        const m = 100;
        if (px[a] < m) fx += (m - px[a]) * 0.3;
        if (px[a] > W - m) fx -= (px[a] - (W - m)) * 0.3;
        if (py[a] < m) fy += (m - py[a]) * 0.3;
        if (py[a] > H - m) fy -= (py[a] - (H - m)) * 0.3;
        const nx = Math.max(50, Math.min(W - 50, px[a] + fx));
        const ny = Math.max(50, Math.min(H - 50, py[a] + fy));
        if (Math.abs(nx - px[a]) > 0.5 || Math.abs(ny - py[a]) > 0.5) moved++;
        px[a] = nx;
        py[a] = ny;
      }
      if (moved < inc.length / 100) break; // converged
    }
  }

  // --- build output ---
  const arr = [...include];
  const idOf = new Map(arr.map((v, i) => [v, i]));
  const gNodes = arr.map((v, i) => ({
    id: i,
    title: title(v),
    inDeg: inDeg[v],
    flow: 0,
    isCycle: cycSet.has(v),
    group: Math.min(groupOf.get(v) ?? 0, 4),
    famous: famousSet.has(title(v)),
    deadEnd: succ[v] === -1,
    target: null as string | null,
    url: wikiUrl(title(v)),
    x: +Math.max(50, Math.min(W - 50, px[v])).toFixed(1),
    y: +Math.max(50, Math.min(H - 50, py[v])).toFixed(1),
  }));
  // flow counts
  {
    const byId = new Map(gNodes.map((n) => [n.title, n]));
    const succTitle = new Map<number, string>();
    for (const v of arr) if (succ[v] >= 0) succTitle.set(v, title(succ[v]));
    for (const v of arr) {
      let cur = v;
      const seen = new Set<number>();
      while (cur >= 0 && !seen.has(cur) && seen.size < 60) {
        seen.add(cur);
        gNodes[idOf.get(v)!].flow++;
        cur = succ[cur];
      }
    }
  }
  const gEdges: Array<{ source: number; target: number }> = [];
  const ek = new Set<string>();
  for (const v of arr) {
    if (succ[v] < 0) continue;
    const t = idOf.get(succ[v]);
    if (t === undefined) continue;
    const s = idOf.get(v)!;
    const k = s + "-" + t;
    if (!ek.has(k)) {
      ek.add(k);
      gEdges.push({ source: s, target: t });
    }
  }
  for (const e of gEdges) gNodes[e.source].target = gNodes[e.target].title;

  const loops = clusterAttractors.map(([a, b]) => ({
    cycle: attractors[a].nodes.map((n) => title(n)),
    basin: b,
    pct: +((100 * b) / N).toFixed(1),
    minor: false,
  }));
  return { nodes: gNodes, edges: gEdges, loops, mainspace: N };
}

const server = http.createServer(async (req, res) => {
  const url = new URL(req.url ?? "/", `http://localhost:${PORT}`);
  const q = url.searchParams;
  try {
    if (url.pathname === "/" || url.pathname === "/index.html") {
      res.writeHead(200, { "Content-Type": "text/html; charset=utf-8" });
      res.end(readSafe(DASHBOARD) ?? "dashboard html missing");
      return;
    }
    if (url.pathname === "/api/summary") {
      const wiki = q.get("wiki") ?? "osrs";
      const data = readSafe(path.join(OUT, wiki, "summary.json"));
      if (!data) {
        res.writeHead(404);
        res.end(`no summary for wiki=${wiki} — run link-analysis.ts first`);
        return;
      }
      json(res, 200, JSON.parse(data));
      return;
    }
    if (url.pathname === "/api/stats") {
      const wiki = q.get("wiki") ?? "osrs";
      const rank = (q.get("rank") ?? "strict1").replace(/[^a-z0-9]+/gi, "");
      const data = readSafe(path.join(OUT, wiki, `stats-r${rank}.json`));
      if (!data) {
        res.writeHead(404);
        res.end(`no stats for wiki=${wiki} rank=${rank}`);
        return;
      }
      json(res, 200, JSON.parse(data));
      return;
    }
    if (url.pathname === "/api/graph") {
      const wiki = q.get("wiki") ?? "osrs";
      const rank = q.get("rank") ?? "strict1";
      const detail = Math.max(1, Math.min(4, Number(q.get("detail") ?? 2)));
      if (!fs.existsSync(sqlitePath(wiki))) {
        res.writeHead(404);
        res.end(`wiki ${wiki} not extracted yet`);
        return;
      }
      try {
        json(res, 200, await computeGraph(wiki, rank, detail));
      } catch (e) {
        res.writeHead(500);
        res.end((e as Error).message);
      }
      return;
    }
    if (url.pathname === "/api/chain") {
      const wiki = q.get("wiki") ?? "osrs";
      const rank = q.get("rank") ?? "strict1";
      const title = q.get("title") ?? "";
      if (!fs.existsSync(sqlitePath(wiki))) {
        res.writeHead(404);
        res.end(`wiki ${wiki} not extracted yet`);
        return;
      }
      try {
        json(res, 200, await handleChain(wiki, rank, title));
      } catch (e) {
        res.writeHead(404);
        res.end((e as Error).message);
      }
      return;
    }
    if (url.pathname === "/api/random") {
      const wiki = q.get("wiki") ?? "osrs";
      const rank = q.get("rank") ?? "strict1";
      const data = await loadWiki(wiki);
      const titles = [...data.titles.values()];
      const title = titles[Math.floor(Math.random() * titles.length)];
      json(res, 200, await handleChain(wiki, rank, title));
      return;
    }
    if (url.pathname === "/api/search") {
      const wiki = q.get("wiki") ?? "osrs";
      const query = (q.get("q") ?? "").replace(/[%_]/g, "");
      const db = createClient({ url: `file:${sqlitePath(wiki)}` });
      const r = await db.execute({
        sql: "SELECT title FROM page WHERE title LIKE ? ORDER BY LENGTH(title) LIMIT 12",
        args: [`%${query}%`],
      });
      json(res, 200, { titles: r.rows.map((row) => String(row.title)) });
      return;
    }
    if (url.pathname === "/api/export") {
      const wiki = q.get("wiki") ?? "osrs";
      const rank = (q.get("rank") ?? "strict1").replace(/[^a-z0-9]+/gi, "");
      const what = q.get("what") ?? "distances";
      if (!["distances", "indegree", "attractors"].includes(what)) {
        res.writeHead(400);
        res.end("what must be distances|indegree|attractors");
        return;
      }
      const file = path.join(OUT, wiki, `${what}-r${rank}.csv`);
      if (!fs.existsSync(file)) {
        res.writeHead(404);
        res.end("not computed for this rank");
        return;
      }
      res.writeHead(200, {
        "Content-Type": "text/csv; charset=utf-8",
        "Content-Disposition": `attachment; filename="${what}-r${rank}-${wiki}.csv"`,
      });
      fs.createReadStream(file).pipe(res);
      return;
    }
    res.writeHead(404);
    res.end("not found");
  } catch (e) {
    res.writeHead(500);
    res.end((e as Error).message);
  }
});

server.listen(PORT, () => {
  console.log(`Link Lab running → http://localhost:${PORT}`);
  console.log(`  data dir: ${OUT}`);
  console.log(
    `  available: ${fs.existsSync(OUT) ? fs.readdirSync(OUT).join(", ") : "(nothing yet)"}`,
  );
});
