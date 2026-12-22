/**
 * One-off backfill: register every mainspace article and fetch content for
 * any `wiki_page` row that has none.
 *
 * This is the standalone equivalent of the `dumpAllPagesPageList` +
 * `dumpPagesWithMissingContent` pipeline steps, for use against an existing
 * database without re-running the full dump (page lists, modules, redirect
 * sweep, extraction). Safe to re-run — every step is idempotent.
 *
 * Usage (from wiki-scraper/):
 *   npx tsx scripts/backfill-all-pages.ts
 *
 * Works for either wiki via env overrides:
 *   DB_PATH=data/database-rs3.sqlite WIKI_ORIGIN=https://runescape.wiki \
 *     UA_LABEL=rs3 npx tsx scripts/backfill-all-pages.ts
 *
 * Phases:
 *   1. `list=allpages` (ns=0, non-redirects) → upsert slim rows.
 *   2. Rows with NULL text → `prop=revisions` content fetch (50/req).
 *   3. Rows with empty aliases → `prop=redirects` alias fetch (50/req,
 *      rdcontinue-paginated so redirect-heavy batches don't truncate).
 *
 * PHASES=1,2,3 (default: all). e.g. PHASES=3 repairs aliases only.
 */
import { createClient } from "@libsql/client";
import * as path from "path";

const DB_PATH = process.env.DB_PATH
  ? path.resolve(process.env.DB_PATH)
  : path.resolve(__dirname, "../data/database.sqlite");
const API = `${process.env.WIKI_ORIGIN ?? "https://oldschool.runescape.wiki"}/api.php`;
// Wiki etiquette: identify the operator with a contact, at most 1 request/second.
const UA = `parsed-${process.env.UA_LABEL ?? "osrs"} link-toolkit - Anyny0 - antony@osrs.cloud`;

const REQUEST_INTERVAL_MS = 1000;
const TITLES_PER_REQUEST = 50; // MediaWiki cap for anonymous/bot users
const UPSERT_BATCH = 250; // 3 vars per row — stay under SQLite's 999 limit
const UPDATE_BATCH = 50; // 4 vars per row

const db = createClient({ url: `file:${DB_PATH}` });

let lastRequestAt = 0;
async function throttledFetch(body: URLSearchParams): Promise<any> {
  for (let attempt = 1; ; attempt++) {
    const wait = REQUEST_INTERVAL_MS - (Date.now() - lastRequestAt);
    if (wait > 0) await new Promise((r) => setTimeout(r, wait));
    lastRequestAt = Date.now();
    const res = await fetch(API, {
      method: "POST",
      headers: {
        "User-Agent": UA,
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body,
    });
    if (res.status === 429 || res.status >= 500) {
      if (attempt >= 5) throw new Error(`wiki api ${res.status} after ${attempt} attempts`);
      console.log(`  api ${res.status}, backing off (${attempt})...`);
      await new Promise((r) => setTimeout(r, 3000 * attempt));
      continue;
    }
    if (!res.ok) throw new Error(`wiki api ${res.status}`);
    return res.json();
  }
}

async function retryDb<T>(fn: () => Promise<T>, tries = 8): Promise<T> {
  for (let a = 1; ; a++) {
    try {
      return await fn();
    } catch (e: any) {
      if (a === tries || !/lock|busy/i.test(String(e?.message))) throw e;
      await new Promise((r) => setTimeout(r, 300 * a));
    }
  }
}

// ---------------------------------------------------------------------------
// Phase 1 — list=allpages → upsert slim rows
// ---------------------------------------------------------------------------
async function phase1(): Promise<Set<number>> {
  console.log("Phase 1: list=allpages (ns=0, non-redirects)");
  const existing = new Set<number>(
    (await retryDb(() => db.execute("SELECT id FROM wiki_page"))).rows.map((r) => Number(r.id)),
  );
  console.log(`  existing rows: ${existing.size}`);

  const batch: Array<{ id: number; title: string }> = [];
  let inserted = 0;
  let apcontinue: string | undefined;
  let listed = 0;

  for (;;) {
    const body = new URLSearchParams({
      action: "query",
      format: "json",
      formatversion: "2",
      list: "allpages",
      aplimit: "500",
      apnamespace: "0",
      apfilterredir: "nonredirects",
      apminsize: "5",
    });
    if (apcontinue) body.set("apcontinue", apcontinue);

    const data = await throttledFetch(body);
    const pages: Array<{ pageid: number; title: string }> = data?.query?.allpages ?? [];
    listed += pages.length;

    for (const p of pages) batch.push({ id: p.pageid, title: p.title });

    while (batch.length >= UPSERT_BATCH) {
      const chunk = batch.splice(0, UPSERT_BATCH);
      await upsertRows(chunk, existing, (n) => (inserted += n));
    }

    apcontinue = data?.continue?.apcontinue;
    if (!apcontinue) break;
  }
  if (batch.length > 0) await upsertRows(batch, existing, (n) => (inserted += n));

  console.log(`  listed ${listed} mainspace articles, ${inserted} were new`);
  return existing;
}

async function upsertRows(
  rows: Array<{ id: number; title: string }>,
  existing: Set<number>,
  countNew: (n: number) => void,
): Promise<void> {
  const statements = rows.map((r) => {
    if (!existing.has(r.id)) countNew(1);
    return {
      sql: `INSERT INTO wiki_page (id, title, namespace) VALUES (?, ?, 0)
            ON CONFLICT(id) DO UPDATE SET title = excluded.title, namespace = 0`,
      args: [r.id, r.title],
    };
  });
  await retryDb(() => db.batch(statements as any));
}

// ---------------------------------------------------------------------------
// Phase 2 — fetch content for rows with NULL text
// ---------------------------------------------------------------------------
async function phase2(): Promise<void> {
  const rows = (await retryDb(() => db.execute("SELECT id FROM wiki_page WHERE text IS NULL")))
    .rows;
  const ids = rows.map((r) => Number(r.id));
  console.log(`Phase 2: fetch content for ${ids.length} pages with missing text`);
  if (ids.length === 0) return;

  let done = 0;
  let failed = 0;
  for (let i = 0; i < ids.length; i += TITLES_PER_REQUEST) {
    const chunk = ids.slice(i, i + TITLES_PER_REQUEST);
    const body = new URLSearchParams({
      action: "query",
      format: "json",
      formatversion: "2",
      prop: "revisions",
      rvprop: "content|ids",
      rvslots: "main",
      pageids: chunk.join("|"),
    });
    const data = await throttledFetch(body);
    const updates: Array<{ sql: string; args: any[] }> = [];
    for (const page of data?.query?.pages ?? []) {
      const content = page?.revisions?.[0]?.slots?.main?.content;
      const revid = page?.revisions?.[0]?.revid;
      if (typeof content !== "string" || typeof revid !== "number") continue;
      updates.push({
        sql: `UPDATE wiki_page SET text = ?, revision_id = ?, full_revision_id = ? WHERE id = ?`,
        args: [content, revid, revid, page.pageid],
      });
    }
    if (updates.length > 0) {
      for (let u = 0; u < updates.length; u += UPDATE_BATCH) {
        await retryDb(() => db.batch(updates.slice(u, u + UPDATE_BATCH) as any));
      }
    }
    failed += chunk.length - updates.length;
    done += chunk.length;
    if (done % 1000 < TITLES_PER_REQUEST) {
      console.log(`  ${done} / ${ids.length} (unresolved so far: ${failed})`);
    }
  }
  console.log(`  done: ${done} requested, ${failed} missing/invalid`);
}

// ---------------------------------------------------------------------------
// Phase 3 — aliases (redirects) for rows with no aliases yet
//
// MediaWiki caps the total redirects returned per request (rdlimit, even with
// "max") across ALL titles in the batch and returns an rdcontinue token for
// the remainder. Following the token is essential: without it, a batch of 50
// redirect-heavy titles silently truncates — later pages in the batch get
// zero redirects even though they have dozens (e.g. "Weapons" has 68).
// ---------------------------------------------------------------------------
async function fetchRedirectsPaginated(titles: string[]): Promise<Map<number, string[]>> {
  const byPageId = new Map<number, string[]>();
  let rdcontinue: string | undefined;
  for (;;) {
    const body = new URLSearchParams({
      action: "query",
      format: "json",
      formatversion: "2",
      prop: "redirects",
      rdlimit: "max",
      titles: titles.join("|"),
    });
    if (rdcontinue) body.set("rdcontinue", rdcontinue);
    const data = await throttledFetch(body);
    for (const page of data?.query?.pages ?? []) {
      const list = byPageId.get(Number(page.pageid)) ?? [];
      if (Array.isArray(page.redirects)) {
        for (const r of page.redirects) {
          if (typeof r?.title === "string") list.push(r.title);
        }
      }
      byPageId.set(Number(page.pageid), list);
    }
    rdcontinue = data?.continue?.rdcontinue;
    if (!rdcontinue) return byPageId;
  }
}

async function phase3(): Promise<void> {
  const rows = (
    await retryDb(() =>
      db.execute(
        "SELECT id, title, aliases FROM wiki_page WHERE aliases IS NULL OR aliases = '[]'",
      ),
    )
  ).rows;
  console.log(`Phase 3: fetch aliases for ${rows.length} empty-alias rows`);
  if (rows.length === 0) return;

  let changed = 0;
  for (let i = 0; i < rows.length; i += TITLES_PER_REQUEST) {
    const chunk = rows.slice(i, i + TITLES_PER_REQUEST);
    const byId = new Map(chunk.map((r) => [Number(r.id), r]));
    const redirects = await fetchRedirectsPaginated(chunk.map((r) => String(r.title)));

    const updates: Array<{ sql: string; args: any[] }> = [];
    for (const [pageId, titles] of redirects) {
      const row = byId.get(pageId);
      if (!row || titles.length === 0) continue;
      let aliases: string[] = [];
      try {
        aliases = JSON.parse(String(row.aliases ?? "[]"));
      } catch {
        /* ignore */
      }
      if (!Array.isArray(aliases)) aliases = [];
      const set = new Set(aliases);
      let dirty = false;
      for (const t of titles) {
        if (!set.has(t)) {
          set.add(t);
          aliases.push(t);
          dirty = true;
        }
      }
      if (dirty) {
        changed++;
        updates.push({
          sql: `UPDATE wiki_page SET aliases = ? WHERE id = ?`,
          args: [JSON.stringify(aliases), pageId],
        });
      }
    }
    for (let u = 0; u < updates.length; u += UPDATE_BATCH) {
      await retryDb(() => db.batch(updates.slice(u, u + UPDATE_BATCH) as any));
    }
    if ((i / TITLES_PER_REQUEST) % 10 === 9) {
      console.log(`  ${i + chunk.length} / ${rows.length} (${changed} with new aliases)`);
    }
  }
  console.log(`  done: ${changed} pages gained aliases`);
}

async function main() {
  const t0 = Date.now();
  // PHASES=1,2,3 (default: all). e.g. PHASES=3 repairs aliases only.
  const phases = new Set((process.env.PHASES ?? "1,2,3").split(","));
  if (phases.has("1")) await phase1();
  if (phases.has("2")) await phase2();
  if (phases.has("3")) await phase3();
  console.log(`Backfill complete in ${Math.round((Date.now() - t0) / 1000)}s`);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
