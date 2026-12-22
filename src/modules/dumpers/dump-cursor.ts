/**
 * KV bookkeeping for the incremental wiki dump, shared by the OSRS and RS3
 * dev services.
 *
 * Two keys, so a failed dump can't lose edits:
 * - {@link LAST_DUMP_STARTED_KEY}: stamped when a dump starts. Only drives the
 *   `MIN_REFRESH_HOURS` skip gate (a crashing dump is not retried on every
 *   cron tick).
 * - {@link LAST_DUMP_KEY}: the recentchanges cursor. Set to the start time of
 *   the last dump that *completed*, so the next run re-reads every edit made
 *   since then. Keeps its historical name so existing DBs carry over.
 */

/** Start time of the last dump that completed (the recentchanges cursor). */
export const LAST_DUMP_KEY = "last_wiki_dump_at";

/** Start time of the last dump attempt (successful or not). */
export const LAST_DUMP_STARTED_KEY = "last_wiki_dump_started_at";

/**
 * A daily cron fires at roughly the same time every day, so a gate of
 * exactly 24h would skip every other run whenever today's start lands a few
 * seconds before yesterday's. Allow this much slack (at most half the gate).
 */
const SKIP_GATE_GRACE_MS = 60 * 60 * 1000;

export interface KvStore {
  getKv(key: string): Promise<string | undefined>;
  setKv(key: string, value: string): Promise<void>;
}

/**
 * True when the previous dump attempt started less than `minRefreshHours`
 * (minus a grace period) ago. `minRefreshHours` comes from
 * `MIN_REFRESH_HOURS`, which defaults to 24 through the Joi schema in
 * `app.module.ts`; `0` disables the gate. DBs from before the started-at key
 * existed fall back to the cursor key.
 */
export async function shouldSkipDump(
  kv: KvStore,
  minRefreshHours: string | number | undefined,
  now: Date = new Date(),
): Promise<boolean> {
  const minHours = Number(minRefreshHours ?? 0);
  if (!minHours || minHours <= 0) return false;

  const last = (await kv.getKv(LAST_DUMP_STARTED_KEY)) ?? (await kv.getKv(LAST_DUMP_KEY));
  if (!last) return false;
  const lastMs = new Date(last).getTime();
  if (Number.isNaN(lastMs)) return false;

  const minMs = minHours * 60 * 60 * 1000;
  const grace = Math.min(SKIP_GATE_GRACE_MS, minMs / 2);
  return now.getTime() - lastMs < minMs - grace;
}

/**
 * Runs `dump(cursor)` and only advances the cursor once it resolved. The
 * cursor passed in is the start of the last completed dump (`null` on a
 * fresh DB, which makes the dump re-fetch everything).
 */
export async function runIncrementalDump(
  kv: KvStore,
  dump: (since: Date | null) => Promise<void>,
  now: () => Date = () => new Date(),
): Promise<void> {
  const startedAt = now().toISOString();
  await kv.setKv(LAST_DUMP_STARTED_KEY, startedAt);
  const cursor = await kv.getKv(LAST_DUMP_KEY);
  await dump(cursor ? new Date(cursor) : null);
  await kv.setKv(LAST_DUMP_KEY, startedAt);
}
