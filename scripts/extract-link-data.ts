/**
 * extract-link-data.ts — build the link-analysis dataset for one wiki.
 *
 * Parses every mainspace page's wikitext into an ORDERED list of prose links
 * (structural exclusions: templates/infoboxes, tables, refs, comments,
 * galleries, file/category/interwiki links, [[#section]] links), recording
 * for each link whether it sat inside parentheses or was italicised. Redirect
 * targets are resolved to page ids via stored aliases.
 *
 * Output: output/link-analysis/<wiki>.sqlite
 *   page(id, title)                       — mainspace corpus
 *   link(page_id, rank, target_id, paren, italic)   — rank starts at 1
 *   meta(key, value)
 *
 * Why flags: the canonical first-link game skips parenthesised/italicised
 * links, but Nth-link walks use the raw order — both are computable from
 * this one table without re-parsing wikitext.
 *
 * Usage:
 *   npx tsx scripts/extract-link-data.ts --wiki osrs
 *   npx tsx scripts/extract-link-data.ts --wiki rs3
 */
import { createClient } from "@libsql/client";
import * as fs from "fs";
import * as path from "path";

const WIKIS = {
  osrs: { db: "data/database.sqlite" },
  rs3: { db: "data/database-rs3.sqlite" },
} as const;

const wikiArg = process.argv.find((a) => a.startsWith("--wiki="))?.slice(7) ?? "osrs";
if (!(wikiArg in WIKIS)) {
  console.error(`unknown --wiki=${wikiArg}; expected osrs|rs3`);
  process.exit(1);
}
const wiki = wikiArg as keyof typeof WIKIS;

const DB_PATH = path.resolve(__dirname, "..", WIKIS[wiki].db);
const OUT_DIR = path.resolve(__dirname, "../output/link-analysis");
const OUT_PATH = path.join(OUT_DIR, `${wiki}.sqlite`);
fs.mkdirSync(OUT_DIR, { recursive: true });
if (fs.existsSync(OUT_PATH)) fs.rmSync(OUT_PATH);

const src = createClient({ url: `file:${DB_PATH}` });
const out = createClient({ url: `file:${OUT_PATH}` });

// Interwiki prefixes (not covered by siteinfo namespaces).
const INTERWIKI = new Set([
  "w",
  "wikipedia",
  "wp",
  "wiktionary",
  "wikt",
  "m",
  "mw",
  "meta",
  "commons",
  "s",
  "b",
  "q",
  "nov",
  "osw",
  "rsw",
  "zh",
  "de",
  "fr",
  "es",
  "pt",
  "nl",
  "lv",
  "fi",
  "pl",
  "tr",
]);

/**
 * Namespace names to skip ([[Transcript:...]], [[Update:...]], [[File:...]] …).
 * Fetched live from the wiki so the list is authoritative for either game —
 * the video's "IPA pages aren't true articles" rule. Falls back to a static
 * list if the wiki is unreachable.
 */
async function fetchNamespaceNames(): Promise<Set<string>> {
  const fallback = [
    "file",
    "image",
    "category",
    "cat",
    "template",
    "module",
    "user",
    "mediawiki",
    "help",
    "portal",
    "draft",
    "talk",
    "update",
    "transcript",
    "poll",
    "calculator",
    "chisel",
    "bestiary",
    "exchange",
    "map",
    "signatures",
    "user talk",
    "project",
    "osrs wiki",
    "runescape wiki",
  ];
  const ns = new Set<string>(fallback);
  const origin =
    process.env.WIKI_ORIGIN ??
    (wiki === "rs3" ? "https://runescape.wiki" : "https://oldschool.runescape.wiki");
  try {
    const res = await fetch(
      `${origin}/api.php?action=query&meta=siteinfo&siprop=namespaces&format=json`,
      {
        headers: { "User-Agent": `parsed-${wiki} link-toolkit - Anyny0 - antony@osrs.cloud` },
      },
    );
    const data = (await res.json()) as {
      query?: {
        namespaces?: Record<string, { name?: string; canonical?: string; aliases?: string[] }>;
      };
    };
    for (const info of Object.values(data.query?.namespaces ?? {})) {
      for (const name of [info.name, info.canonical, ...(info.aliases ?? [])]) {
        if (name && name.trim()) ns.add(name.trim().toLowerCase());
      }
    }
    console.log(`namespaces fetched: ${[...ns].length} names`);
  } catch (e) {
    console.log(`namespace fetch failed (${(e as Error).message}); using static fallback`);
  }
  return ns;
}

let SKIP_NS = new Set<string>([
  "file",
  "image",
  "category",
  "cat",
  "template",
  "module",
  "user",
  "mediawiki",
  "help",
  "portal",
  "draft",
  "talk",
  "update",
  "transcript",
  "poll",
  "calculator",
  "chisel",
  "bestiary",
  "exchange",
  "map",
  "signatures",
]);

function stripCommentsAndRefs(text: string): string {
  return text
    .replace(/<!--[\s\S]*?-->/g, "")
    .replace(/<ref[^>]*\/\s*>/gi, "")
    .replace(/<ref[^>]*>[\s\S]*?<\/ref\s*>/gi, "")
    .replace(/<gallery[\s\S]*?<\/gallery\s*>/gi, "");
}
function stripTemplates(text: string): string {
  let prev: string;
  do {
    prev = text;
    text = text.replace(/\{\{[^{}]*\}\}/g, "");
  } while (text !== prev);
  return text;
}
function stripTables(text: string): string {
  let prev: string;
  do {
    prev = text;
    text = text.replace(/\{\|(?:(?!\{\|)[\s\S])*?\|\}/g, "");
  } while (text !== prev);
  return text;
}
function tokenizeLinks(text: string): Array<{ start: number; end: number; raw: string }> {
  const spans: Array<{ start: number; end: number; raw: string }> = [];
  const stack: number[] = [];
  let i = 0;
  while (i < text.length - 1) {
    if (text[i] === "[" && text[i + 1] === "[") {
      stack.push(i);
      i += 2;
    } else if (text[i] === "]" && text[i + 1] === "]") {
      const s = stack.pop();
      if (s === undefined) {
        i += 2;
        continue;
      }
      if (stack.length === 0) spans.push({ start: s, end: i + 2, raw: text.slice(s + 2, i) });
      i += 2;
    } else i++;
  }
  return spans;
}
function normKey(raw: string): string | null {
  let t = raw.split("|")[0].trim();
  const hash = t.indexOf("#");
  if (hash === 0) return null;
  if (hash > 0) t = t.slice(0, hash).trim();
  if (!t) return null;
  t = t.replace(/_/g, " ");
  t = t
    .replace(/&amp;/g, "&")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&nbsp;/g, " ");
  t = t.replace(/\s+/g, " ").trim();
  if (!t) return null;
  return t.charAt(0).toUpperCase() + t.slice(1);
}

interface ParsedLink {
  rank: number;
  target: string;
  paren: boolean;
  italic: boolean;
}

/** Ordered prose links with paren/italic flags (structural exclusions only). */
function parseLinks(wikitext: string): ParsedLink[] {
  if (!wikitext) return [];
  let text = stripCommentsAndRefs(wikitext);
  const redirect = text.match(/^\s*#redirect\s*:?\s*\[\[([^\]]+)\]\]/i);
  if (redirect) {
    const t = normKey(redirect[1]);
    return t ? [{ rank: 1, target: t, paren: false, italic: false }] : [];
  }
  text = stripTables(stripTemplates(text));
  const spans = tokenizeLinks(text);

  const candidates: Array<{ target: string; start: number; end: number }> = [];
  let masked = "";
  let last = 0;
  for (const s of spans) {
    const target = normKey(s.raw);
    if (!target) continue;
    const m = target.match(/^:?\s*([^:]+):/);
    if (m && SKIP_NS.has(m[1].toLowerCase().trim())) continue;
    masked += text.slice(last, s.start) + `\u0000${candidates.length}\u0000`;
    last = s.end;
    candidates.push({ target, start: s.start, end: s.end });
  }
  masked += text.slice(last);
  if (candidates.length === 0) return [];

  const outLinks: ParsedLink[] = [];
  let depth = 0,
    i = 0,
    rank = 0;
  while (i < masked.length) {
    const c = masked[i];
    if (c === "\u0000") {
      const j = masked.indexOf("\u0000", i + 1);
      const idx = Number(masked.slice(i + 1, j));
      let k = i - 1,
        apostrophes = 0;
      while (k >= 0 && masked[k] === "'") {
        apostrophes++;
        k--;
      }
      const italic = apostrophes > 0 && apostrophes % 3 === 2;
      outLinks.push({ rank: ++rank, target: candidates[idx].target, paren: depth > 0, italic });
      i = j + 1;
    } else {
      if (c === "(") depth++;
      else if (c === ")") depth = Math.max(0, depth - 1);
      i++;
    }
  }
  return outLinks;
}

async function retryDb<T>(fn: () => Promise<T>, tries = 6): Promise<T> {
  for (let a = 1; ; a++) {
    try {
      return await fn();
    } catch (e) {
      if (a === tries || !/lock|busy/i.test(String((e as Error)?.message))) throw e;
      await new Promise((r) => setTimeout(r, 400 * a));
    }
  }
}

async function main() {
  const t0 = Date.now();
  SKIP_NS = await fetchNamespaceNames();
  for (const iw of INTERWIKI) SKIP_NS.add(iw);
  await out.execute(`CREATE TABLE page (id INTEGER PRIMARY KEY, title TEXT NOT NULL)`);
  await out.execute(
    `CREATE TABLE link (page_id INTEGER NOT NULL, rank INTEGER NOT NULL, target_id INTEGER, paren INTEGER NOT NULL DEFAULT 0, italic INTEGER NOT NULL DEFAULT 0, PRIMARY KEY (page_id, rank))`,
  );
  await out.execute(`CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT)`);

  // resolution maps over the whole DB (all pages, any namespace)
  const byKey = new Map<string, number>();
  const byKeyLower = new Map<string, number>();
  const aliasKey = new Map<string, number>();
  const aliasKeyLower = new Map<string, number>();
  const mainspace: Array<{ id: number; title: string; text: string }> = [];

  let lastId = -1;
  for (;;) {
    const res = await retryDb(() =>
      src.execute({
        sql: "SELECT id, title, namespace, aliases, text FROM wiki_page WHERE id > ? ORDER BY id LIMIT 1500",
        args: [lastId],
      }),
    );
    for (const r of res.rows) {
      lastId = Number(r.id);
      let aliases: unknown[] = [];
      try {
        aliases = JSON.parse(String(r.aliases ?? "[]"));
      } catch {
        /* ignore */
      }
      if (!Array.isArray(aliases)) aliases = [];
      byKey.set(String(r.title), Number(r.id));
      byKeyLower.set(String(r.title).toLowerCase(), Number(r.id));
      for (const a of aliases) {
        const k = String(a).charAt(0).toUpperCase() + String(a).slice(1);
        if (!aliasKey.has(k)) aliasKey.set(k, Number(r.id));
        if (!aliasKeyLower.has(k.toLowerCase())) aliasKeyLower.set(k.toLowerCase(), Number(r.id));
      }
      if (Number(r.namespace) === 0) {
        mainspace.push({
          id: Number(r.id),
          title: String(r.title),
          text: typeof r.text === "string" ? r.text : "",
        });
      }
    }
    if (res.rows.length < 1500) break;
  }
  console.log(
    `[${wiki}] corpus pages: ${mainspace.length}, resolution titles: ${byKey.size}, aliases: ${aliasKey.size}`,
  );

  const resolve = (t: string): number | null => {
    const hit =
      byKey.get(t) ??
      aliasKey.get(t) ??
      byKeyLower.get(t.toLowerCase()) ??
      aliasKeyLower.get(t.toLowerCase());
    return hit !== undefined ? hit : null;
  };

  let pageStmts: Array<{ sql: string; args: Array<number | string> }> = [];
  let linkStmts: Array<{ sql: string; args: Array<number | null> }> = [];
  let totalPages = 0,
    totalLinks = 0;

  const flush = async () => {
    if (pageStmts.length) await retryDb(() => out.batch(pageStmts as never));
    pageStmts = [];
    for (let i = 0; i < linkStmts.length; i += 150) {
      await retryDb(() => out.batch(linkStmts.slice(i, i + 150) as never));
    }
    linkStmts = [];
  };

  for (const p of mainspace) {
    totalPages++;
    pageStmts.push({ sql: "INSERT INTO page (id, title) VALUES (?, ?)", args: [p.id, p.title] });
    for (const l of parseLinks(p.text)) {
      totalLinks++;
      linkStmts.push({
        sql: "INSERT INTO link (page_id, rank, target_id, paren, italic) VALUES (?, ?, ?, ?, ?)",
        args: [p.id, l.rank, resolve(l.target), l.paren ? 1 : 0, l.italic ? 1 : 0],
      });
    }
    if (pageStmts.length >= 200) await flush();
  }
  await flush();

  const meta: Record<string, string> = {
    wiki,
    generatedAt: new Date().toISOString(),
    pages: String(totalPages),
    links: String(totalLinks),
    rules:
      "ordered prose links; excluded: templates/infoboxes, tables, refs, comments, galleries, file/category/interwiki links, [[#section]]; paren/italic flags recorded; redirects resolved via aliases",
    sourceDb: WIKIS[wiki].db,
  };
  for (const [k, v] of Object.entries(meta)) {
    await out.execute({ sql: "INSERT INTO meta (key, value) VALUES (?, ?)", args: [k, v] });
  }
  console.log(
    `[${wiki}] done: ${totalPages} pages, ${totalLinks} links in ${Math.round((Date.now() - t0) / 1000)}s → ${OUT_PATH}`,
  );
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
