import { describe, expect, it } from "vitest";
import {
  LAST_DUMP_KEY,
  LAST_DUMP_STARTED_KEY,
  runIncrementalDump,
  shouldSkipDump,
  type KvStore,
} from "./dump-cursor";

function memoryKv(
  initial: Record<string, string> = {},
): KvStore & { data: Record<string, string> } {
  const data = { ...initial };
  return {
    data,
    getKv: async (key) => data[key],
    setKv: async (key, value) => {
      data[key] = value;
    },
  };
}

const T0 = new Date("2026-12-20T06:00:09.000Z");
const T1 = new Date("2026-12-21T06:00:05.000Z");

describe("runIncrementalDump", () => {
  it("passes the previous cursor and advances it to this run's start after success", async () => {
    const kv = memoryKv({ [LAST_DUMP_KEY]: T0.toISOString() });
    const seen: Array<Date | null> = [];

    await runIncrementalDump(
      kv,
      async (since) => void seen.push(since),
      () => T1,
    );

    expect(seen).toEqual([T0]);
    expect(kv.data[LAST_DUMP_KEY]).toBe(T1.toISOString());
    expect(kv.data[LAST_DUMP_STARTED_KEY]).toBe(T1.toISOString());
  });

  it("keeps the cursor when the dump fails, but stamps the start for the skip gate", async () => {
    const kv = memoryKv({ [LAST_DUMP_KEY]: T0.toISOString() });

    await expect(
      runIncrementalDump(
        kv,
        async () => {
          throw new Error("wiki down");
        },
        () => T1,
      ),
    ).rejects.toThrow("wiki down");

    expect(kv.data[LAST_DUMP_KEY]).toBe(T0.toISOString());
    expect(kv.data[LAST_DUMP_STARTED_KEY]).toBe(T1.toISOString());

    // The next successful run still starts from T0, so no edit is lost.
    const seen: Array<Date | null> = [];
    await runIncrementalDump(kv, async (since) => void seen.push(since));
    expect(seen).toEqual([T0]);
  });

  it("passes null on a fresh DB", async () => {
    const kv = memoryKv();
    const seen: Array<Date | null> = [];
    await runIncrementalDump(
      kv,
      async (since) => void seen.push(since),
      () => T1,
    );
    expect(seen).toEqual([null]);
  });
});

describe("shouldSkipDump", () => {
  it("is disabled by MIN_REFRESH_HOURS=0 or unset", async () => {
    const kv = memoryKv({ [LAST_DUMP_STARTED_KEY]: T1.toISOString() });
    expect(await shouldSkipDump(kv, "0", T1)).toBe(false);
    expect(await shouldSkipDump(kv, undefined, T1)).toBe(false);
  });

  it("skips when the last attempt started recently", async () => {
    const kv = memoryKv({ [LAST_DUMP_STARTED_KEY]: T1.toISOString() });
    expect(await shouldSkipDump(kv, "24", new Date(T1.getTime() + 2 * 3600_000))).toBe(true);
  });

  it("does not skip a daily run that fires a few seconds earlier than yesterday's", async () => {
    // Regression: with a strict 24h gate, 06:00:05 today vs 06:00:09
    // yesterday was "23h59m56s ago" and the dump was skipped every other day.
    const kv = memoryKv({ [LAST_DUMP_STARTED_KEY]: T0.toISOString() });
    expect(await shouldSkipDump(kv, "24", T1)).toBe(false);
  });

  it("falls back to the cursor key on DBs from before the started-at key", async () => {
    const kv = memoryKv({ [LAST_DUMP_KEY]: T1.toISOString() });
    expect(await shouldSkipDump(kv, "24", new Date(T1.getTime() + 3600_000))).toBe(true);
    expect(await shouldSkipDump(memoryKv(), "24", T1)).toBe(false);
  });
});
