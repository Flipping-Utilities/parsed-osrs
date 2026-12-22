import type { Logger } from "@nestjs/common";
import { and, eq, inArray, isNotNull, isNull, lt, or } from "drizzle-orm";
import type { DatabaseService } from "../database/database.service";
import { WikiPage } from "../database/schema";
import type { WikiRequestService } from "../wiki/wikiRequest.service";

/** MediaWiki keeps ~30 days of recent changes; stay safely inside that. */
const RECENT_CHANGES_MAX_AGE_MS = 25 * 24 * 60 * 60 * 1000;

/**
 * Recent changes are queried from this long before the cursor, so edits
 * saved while the previous dump was starting (or with a slightly skewed
 * timestamp) are not missed. Re-seeing a page is free: its revid matches.
 */
export const RECENT_CHANGES_OVERLAP_MS = 10 * 60 * 1000;

/** Each update binds 2–3 variables; stay well under SQLite's limit. */
const UPDATE_BATCH = 250;

/**
 * Namespaces of the pages the DB tracks (ns 0 plus the game's `Update:`
 * namespace today). Read from the DB rather than hardcoded per game so the
 * recentchanges filter follows whatever the page-list dumps register.
 * Returns `undefined` (no filter) if any row lacks a namespace.
 */
async function trackedNamespaces(
  db: ReturnType<DatabaseService["getDb"]>,
): Promise<number[] | undefined> {
  const rows = await db
    .selectDistinct({ namespace: WikiPage.namespace })
    .from(WikiPage)
    .where(isNotNull(WikiPage.text));
  if (rows.length === 0 || rows.some((r) => r.namespace === null)) return undefined;
  return rows.map((r) => r.namespace as number).sort((a, b) => a - b);
}

/**
 * Re-fetches pages already in the DB whose wiki content changed since
 * `since` (the start of the last dump that completed).
 *
 * `dumpPagesWithMissingContent` only fills pages that have never been
 * fetched, so without this step edits to known pages are never picked up.
 *
 * - `since` within the recent-changes window: bump `revision_id` of every
 *   changed page to its latest wiki revision (recentchanges starts
 *   {@link RECENT_CHANGES_OVERLAP_MS} before `since`), then re-fetch those
 *   pages (`dumpPagesByIds` refetches rows where
 *   `revision_id != full_revision_id`).
 * - `since` missing or too old: invalidate every fetched page
 *   (`full_revision_id = NULL`) and re-fetch all of them (~1 request per 50
 *   pages). If this dies half-way, the invalidated rows are picked up by
 *   `PageContentDumper.dumpDirtyPages` on the next run.
 *
 * Both branches persist `revision_id` before fetching, so a failed fetch
 * leaves the row dirty rather than silently stale.
 */
export async function refreshChangedPages(opts: {
  db: ReturnType<DatabaseService["getDb"]>;
  wiki: WikiRequestService;
  logger: Logger;
  since: Date | null;
  dumpPagesByIds: (ids: number[], label: string) => Promise<unknown>;
}): Promise<void> {
  const { db, wiki, logger, since, dumpPagesByIds } = opts;

  if (
    !since ||
    Number.isNaN(since.getTime()) ||
    Date.now() - since.getTime() > RECENT_CHANGES_MAX_AGE_MS
  ) {
    logger.log(
      `Refresh changed pages: previous dump ${since?.toISOString() ?? "unknown"} is outside the ` +
        "recent-changes window, re-fetching every page",
    );
    await db.update(WikiPage).set({ fullfetchRevisionId: null }).where(isNotNull(WikiPage.text));
    const rows = await db
      .select({ id: WikiPage.id })
      .from(WikiPage)
      .where(isNotNull(WikiPage.text));
    await dumpPagesByIds(
      rows.map((r) => r.id),
      "Refreshing all pages",
    );
    return;
  }

  const rcStart = new Date(since.getTime() - RECENT_CHANGES_OVERLAP_MS);
  const namespaces = await trackedNamespaces(db);
  const changed = await wiki.queryChangedPagesSince(rcStart, namespaces);
  logger.log(
    `Refresh changed pages: ${changed.size} pages changed on the wiki since ` +
      `${rcStart.toISOString()} (namespaces ${namespaces?.join("|") ?? "all"})`,
  );
  if (changed.size === 0) return;

  const ids = [...changed.keys()];
  const known: number[] = [];
  for (let i = 0; i < ids.length; i += 500) {
    const chunk = ids.slice(i, i + 500);
    const rows = await db
      .select({ id: WikiPage.id })
      .from(WikiPage)
      .where(and(inArray(WikiPage.id, chunk), isNotNull(WikiPage.text)));
    known.push(...rows.map((r) => r.id));
  }

  for (let i = 0; i < known.length; i += UPDATE_BATCH) {
    const chunk = known.slice(i, i + UPDATE_BATCH);
    await db.batch(
      // @ts-expect-error - drizzle batch typing is overly strict across versions
      chunk.map((id) =>
        db
          .update(WikiPage)
          .set({ revisionId: changed.get(id)! })
          .where(
            and(
              eq(WikiPage.id, id),
              or(isNull(WikiPage.revisionId), lt(WikiPage.revisionId, changed.get(id)!)),
            ),
          ),
      ),
    );
  }

  logger.log(`Refresh changed pages: ${known.length} of them are tracked, re-fetching`);
  await dumpPagesByIds(known, "Refreshing changed pages");
}
