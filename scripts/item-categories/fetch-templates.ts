/**
 * Downloads the navbox `Template:` sources the item-category builder reads into
 * a revid-keyed cache (templates.ts → TEMPLATE_CACHE, git-ignored under output/).
 *
 *   npm run fetch:templates            # then: npm run build:item-categories
 *
 * Candidate templates:
 * - every member of Category:Navbox templates and its subcategories,
 * - every template transcluded on a GE item page in the scraper DB (DB_PATH),
 * - every navbox named by a `nav()` rule in taxonomy.ts.
 *
 * Revision ids are listed first (prop=info, up to 500 per request for category
 * members, 50 per request for loose titles); only templates whose revid
 * differs from the cache are downloaded (50 per request). Non-navbox templates
 * are cached by revid without their text.
 *
 * Requests: User-Agent with contact, at least 1000 ms apart, backoff on 429/5xx.
 */
import { mkdirSync, writeFileSync } from "node:fs";
import path from "node:path";

import { referenced } from "./rules";
import { loadItemPages, loadItems } from "./sources";
import "./taxonomy"; // registers every nav() name in `referenced`
import {
  type CachedTemplate,
  type TemplateCache,
  TEMPLATE_CACHE,
  isNavboxSource,
  NAVBOX_DETECTOR,
  readTemplateCache,
  staleTemplates,
} from "./templates";
import { normTitle } from "./wikitext";

const WIKI = "https://oldschool.runescape.wiki";
const API = `${WIKI}/api.php`;
export const USER_AGENT = "parsed-osrs item-categories - Anyny0 - antony@osrs.cloud";
const INTERVAL_MS = Math.max(1000, Number(process.env.WIKI_REQUEST_INTERVAL_MS ?? 1000));
const MAX_REQUESTS = Number(process.env.MAX_REQUESTS ?? 300);
const MAX_RETRIES = 5;
const ROOT_CATEGORY = "Category:Navbox templates";
/** MediaWiki's per-request cap on `titles` / `pageids` (and on content revisions). */
const BATCH = 50;

interface QueryPage {
  pageid?: number;
  ns: number;
  title: string;
  missing?: boolean;
  invalid?: boolean;
  lastrevid?: number;
  revisions?: Array<{ revid: number; slots?: { main?: { content?: string } } }>;
}
interface QueryResponse {
  continue?: Record<string, string>;
  query?: { pages?: QueryPage[] };
  error?: { code: string; info: string };
}

let lastRequestAt = 0;
let requestCount = 0;

/** One throttled `action=query` GET with retry/backoff on 429, 5xx and network errors. */
async function query(params: Record<string, string>): Promise<QueryResponse> {
  const url = `${API}?${new URLSearchParams({
    action: "query",
    format: "json",
    formatversion: "2",
    ...params,
  })}`;
  for (let attempt = 0; ; attempt++) {
    if (requestCount >= MAX_REQUESTS) {
      throw new Error(`Request budget exhausted (MAX_REQUESTS=${MAX_REQUESTS})`);
    }
    const wait = lastRequestAt + INTERVAL_MS - Date.now();
    if (wait > 0) await sleep(wait);
    lastRequestAt = Date.now();
    requestCount++;
    let retryAfter: number | null = null;
    try {
      const res = await fetch(url, {
        headers: { "User-Agent": USER_AGENT, "Accept-Encoding": "gzip" },
        signal: AbortSignal.timeout(30_000),
      });
      if (res.ok) {
        const body = (await res.json()) as QueryResponse;
        if (body.error) throw new Error(`Wiki API error ${body.error.code}: ${body.error.info}`);
        return body;
      }
      if (res.status !== 429 && res.status < 500) {
        throw new Error(`HTTP ${res.status} for ${url}`);
      }
      retryAfter = Number(res.headers.get("retry-after")) || null;
      console.warn(`[fetch-templates] HTTP ${res.status}, retrying`);
    } catch (e) {
      const transient = e instanceof TypeError || (e as Error).name === "TimeoutError";
      if (!transient) throw e;
      console.warn(`[fetch-templates] ${(e as Error).message}, retrying`);
    }
    if (attempt >= MAX_RETRIES) throw new Error(`Giving up on ${url}`);
    await sleep(retryAfter ? retryAfter * 1000 : Math.min(60_000, 2000 * 2 ** attempt));
  }
}

/** Follows `continue` until the query is exhausted, collecting `query.pages`. */
async function queryAll(params: Record<string, string>): Promise<QueryPage[]> {
  const out: QueryPage[] = [];
  let cont: Record<string, string> = {};
  for (;;) {
    const body = await query({ ...params, ...cont });
    out.push(...(body.query?.pages ?? []));
    if (!body.continue) return out;
    cont = body.continue;
  }
}

function sleep(ms: number) {
  return new Promise((r) => setTimeout(r, ms));
}

const stripNs = (title: string) => title.replace(/^Template:/, "");

/** Template pages (ns 10) in `root` and all its subcategories, with their latest revid. */
async function categoryTemplates(root: string): Promise<QueryPage[]> {
  const seen = new Set<string>([root]);
  const queue = [root];
  const pages = new Map<number, QueryPage>(); // a template can sit in several subcategories
  while (queue.length > 0) {
    const cat = queue.shift()!;
    for (const p of await queryAll({
      generator: "categorymembers",
      gcmtitle: cat,
      gcmtype: "page|subcat",
      gcmlimit: "max",
      prop: "info",
    })) {
      if (p.ns === 14 && !seen.has(p.title)) {
        seen.add(p.title);
        queue.push(p.title);
      } else if (p.ns === 10 && p.pageid) pages.set(p.pageid, p);
    }
  }
  console.log(`[fetch-templates] ${seen.size} categories, ${pages.size} templates`);
  return [...pages.values()];
}

/** Latest revid for loose template titles (redirects followed to their target). */
async function titleInfo(titles: string[]): Promise<QueryPage[]> {
  const pages: QueryPage[] = [];
  for (let i = 0; i < titles.length; i += BATCH) {
    const body = await query({
      titles: titles
        .slice(i, i + BATCH)
        .map((t) => `Template:${t}`)
        .join("|"),
      prop: "info",
      redirects: "1",
    });
    for (const p of body.query?.pages ?? []) {
      if (p.pageid && p.ns === 10 && !p.missing && !p.invalid) pages.push(p);
    }
  }
  return pages;
}

async function main() {
  const t0 = Date.now();
  const cache = readTemplateCache();

  // 1. Candidate list with live revids.
  const live = new Map<number, QueryPage>();
  for (const p of await categoryTemplates(ROOT_CATEGORY)) live.set(p.pageid!, p);
  const known = new Set([...live.values()].map((p) => normTitle(stripNs(p.title))));

  const { geItems } = loadItems();
  const { pageByItem } = await loadItemPages();
  const loose = new Set<string>(referenced.navboxTitles);
  for (const item of geItems) {
    for (const t of pageByItem.get(item.id)?.templates ?? []) loose.add(t);
  }
  const extra = [...loose].map(normTitle).filter((t) => !known.has(t));
  const pages = await titleInfo([...new Set(extra)].sort());
  for (const p of pages) live.set(p.pageid!, p);
  // Rules match navbox names case-insensitively (rules.ts), so compare the same way.
  const liveNames = new Set([...live.values()].map((p) => stripNs(p.title).toLowerCase()));
  const unknownRuleNavboxes = [...referenced.navboxTitles].filter(
    (t) => !liveNames.has(t.toLowerCase()),
  );
  if (unknownRuleNavboxes.length > 0) {
    console.warn(
      `[fetch-templates] taxonomy nav() rules name templates that do not exist: ${unknownRuleNavboxes.join(", ")}`,
    );
  }
  console.log(
    `[fetch-templates] ${extra.length} extra titles from GE item pages + rules (${pages.length} exist), ${live.size} candidates`,
  );

  // 2. Download templates whose revision changed.
  const stale = staleTemplates(
    cache,
    [...live.values()].map((p) => ({ pageid: p.pageid!, revid: p.lastrevid! })),
  );
  const staleIds = new Set(stale);
  const templates: Record<string, CachedTemplate> = {};
  for (const p of live.values()) {
    const prev = cache?.templates[String(p.pageid)];
    if (prev && !staleIds.has(p.pageid!)) templates[String(p.pageid)] = prev;
  }
  for (let i = 0; i < stale.length; i += BATCH) {
    // queryAll: MediaWiki may split a large content batch over `rvcontinue`.
    for (const p of await queryAll({
      pageids: stale.slice(i, i + BATCH).join("|"),
      prop: "revisions",
      rvprop: "content|ids",
      rvslots: "main",
    })) {
      const rev = p.revisions?.[0];
      if (!p.pageid || !rev) continue;
      const text = rev.slots?.main?.content ?? "";
      const navbox = isNavboxSource(text);
      templates[String(p.pageid)] = {
        title: stripNs(p.title),
        pageid: p.pageid,
        revid: rev.revid,
        navbox,
        ...(navbox ? { text } : {}),
      };
    }
  }

  const missingContent = [...live.keys()].filter((id) => !templates[String(id)]);
  if (missingContent.length > 0) {
    throw new Error(`No content returned for page ids ${missingContent.slice(0, 20).join(", ")}`);
  }
  const sorted = Object.fromEntries(
    Object.entries(templates).sort((a, b) => a[1].title.localeCompare(b[1].title)),
  );
  const out: TemplateCache = {
    wiki: WIKI,
    fetchedAt: new Date().toISOString(),
    detector: NAVBOX_DETECTOR,
    templates: sorted,
  };
  mkdirSync(path.dirname(TEMPLATE_CACHE), { recursive: true });
  writeFileSync(TEMPLATE_CACHE, JSON.stringify(out));
  const navboxes = Object.values(sorted).filter((t) => t.navbox).length;
  console.log(
    `[fetch-templates] ${stale.length} downloaded, ${live.size - stale.length} unchanged, ${navboxes} navboxes → ${TEMPLATE_CACHE} (${requestCount} requests, ${((Date.now() - t0) / 1000).toFixed(0)}s)`,
  );
}

main().catch((e) => {
  console.error(`[fetch-templates] ${(e as Error).message}`);
  process.exit(1);
});
