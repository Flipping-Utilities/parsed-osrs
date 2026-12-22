import { describe, expect, it, vi } from "vitest";
import {
  computeRetryDelayMs,
  isRetryableHttpError,
  parseRetryAfter,
  WikiApiError,
  WikiRequestService,
} from "./wikiRequest.service";

type Params = Record<string, string>;
type Reply = { data?: unknown; headers?: Record<string, string> } | { throws: unknown };

/**
 * A WikiRequestService whose axios client is replaced by `handler` and whose
 * timers resolve instantly. Every request's params are recorded.
 */
function makeService(handler: (params: Params, call: number) => Reply) {
  const service = new WikiRequestService();
  const calls: Params[] = [];
  const sleeps: number[] = [];
  const request = vi.fn(async (config: { params?: Params }) => {
    const params = { ...config.params };
    calls.push(params);
    const reply = handler(params, calls.length);
    if ("throws" in reply) throw reply.throws;
    return { data: reply.data, headers: reply.headers ?? {} };
  });
  Object.assign(service as unknown as { client: unknown }, { client: { request } });
  vi.spyOn(
    service as unknown as { sleep: (ms: number) => Promise<void> },
    "sleep",
  ).mockImplementation(async (ms: number) => {
    sleeps.push(ms);
  });
  return { service, calls, sleeps, request };
}

const httpError = (status: number, headers: Record<string, string> = {}) =>
  Object.assign(new Error(`HTTP ${status}`), { response: { status, headers } });

describe("parseRetryAfter", () => {
  it("parses delta-seconds", () => {
    expect(parseRetryAfter("5")).toBe(5000);
    expect(parseRetryAfter("0")).toBe(0);
  });

  it("parses an HTTP-date relative to now", () => {
    const now = Date.parse("Wed, 21 Oct 2026 07:28:00 GMT");
    expect(parseRetryAfter("Wed, 21 Oct 2026 07:28:30 GMT", now)).toBe(30_000);
    // A date in the past means "retry now".
    expect(parseRetryAfter("Wed, 21 Oct 2026 07:00:00 GMT", now)).toBe(0);
  });

  it("returns undefined for missing or garbage values", () => {
    expect(parseRetryAfter(undefined)).toBeUndefined();
    expect(parseRetryAfter("")).toBeUndefined();
    expect(parseRetryAfter("soon")).toBeUndefined();
  });
});

describe("computeRetryDelayMs", () => {
  it("grows exponentially with jitter between 50% and 100% of the step", () => {
    expect(computeRetryDelayMs(0, undefined, () => 0)).toBe(500);
    expect(computeRetryDelayMs(0, undefined, () => 1)).toBe(1000);
    expect(computeRetryDelayMs(3, undefined, () => 0)).toBe(4000);
    expect(computeRetryDelayMs(3, undefined, () => 1)).toBe(8000);
  });

  it("honours Retry-After and caps every delay at 5 minutes", () => {
    expect(computeRetryDelayMs(0, 30_000, () => 0)).toBe(30_000);
    expect(computeRetryDelayMs(0, 3_600_000, () => 0)).toBe(300_000);
    expect(computeRetryDelayMs(30, undefined, () => 1)).toBe(300_000);
  });
});

describe("isRetryableHttpError", () => {
  it.each(["ECONNRESET", "ETIMEDOUT", "EAI_AGAIN", "ECONNREFUSED", "ECONNABORTED"])(
    "retries %s",
    (code) => {
      expect(isRetryableHttpError(Object.assign(new Error(code), { code }))).toBe(true);
    },
  );

  it("retries 429, 5xx and socket hang ups but not 4xx", () => {
    expect(isRetryableHttpError(httpError(429))).toBe(true);
    expect(isRetryableHttpError(httpError(503))).toBe(true);
    expect(isRetryableHttpError(new Error("socket hang up"))).toBe(true);
    expect(isRetryableHttpError(httpError(404))).toBe(false);
  });
});

describe("WikiRequestService.send (via query)", () => {
  it("adds maxlag=5 to every api.php request", async () => {
    const { service, calls } = makeService(() => ({ data: { query: {} } }));
    await service.query({ action: "query", list: "allpages" });
    expect(calls[0]).toMatchObject({ maxlag: "5", action: "query", list: "allpages" });
  });

  it("retries maxlag errors (HTTP 200) using Retry-After, then succeeds", async () => {
    const { service, calls, sleeps } = makeService((_p, call) =>
      call === 1
        ? {
            data: { error: { code: "maxlag", info: "Waiting for a database server" } },
            headers: { "retry-after": "7" },
          }
        : { data: { query: { ok: true } } },
    );
    await expect(service.query({ action: "query" })).resolves.toEqual({ query: { ok: true } });
    expect(calls).toHaveLength(2);
    expect(sleeps.some((ms) => ms >= 7000 && ms < 8000)).toBe(true);
  });

  it("throws WikiApiError for non-retryable API errors without retrying", async () => {
    const { service, calls } = makeService(() => ({
      data: { error: { code: "badcontinue", info: "Invalid continue param" } },
    }));
    await expect(service.query({ action: "query" })).rejects.toBeInstanceOf(WikiApiError);
    expect(calls).toHaveLength(1);
  });

  it("retries network resets and an HTTP-date Retry-After on 429", async () => {
    const later = new Date(Date.now() + 20_000).toUTCString();
    const { service, calls, sleeps } = makeService((_p, call) => {
      if (call === 1) return { throws: Object.assign(new Error("reset"), { code: "ECONNRESET" }) };
      if (call === 2) return { throws: httpError(429, { "retry-after": later }) };
      return { data: { query: {} } };
    });
    await service.query({ action: "query" });
    expect(calls).toHaveLength(3);
    // The HTTP-date is honoured (~20 s), not parsed as NaN.
    expect(sleeps.some((ms) => ms > 15_000 && ms <= 22_000)).toBe(true);
  });

  it("gives up after 8 attempts", async () => {
    const { service, calls } = makeService(() => ({ throws: httpError(503) }));
    await expect(service.query({ action: "query" })).rejects.toThrow("HTTP 503");
    expect(calls).toHaveLength(8);
  });

  it("does not retry a 404", async () => {
    const { service, calls } = makeService(() => ({ throws: httpError(404) }));
    await expect(service.query({ action: "query" })).rejects.toThrow("HTTP 404");
    expect(calls).toHaveLength(1);
  });
});

describe("WikiRequestService.queryAllPagesPromise", () => {
  it("merges the whole continue object into the next request", async () => {
    const { service, calls } = makeService((params) => {
      if (!params.eicontinue) {
        return {
          data: {
            continue: { eicontinue: "10|Foo", continue: "-||" },
            query: { embeddedin: [{ pageid: 1, title: "A" }] },
          },
        };
      }
      return { data: { query: { embeddedin: [{ pageid: 2, title: "B" }] } } };
    });

    const pages = await service.queryAllPagesPromise("embeddedin", {
      action: "query",
      list: "embeddedin",
    });

    expect(pages.map((p) => (p as { pageid: number }).pageid)).toEqual([1, 2]);
    expect(calls).toHaveLength(2);
    expect(calls[0].eicontinue).toBeUndefined();
    expect(calls[1]).toMatchObject({ eicontinue: "10|Foo", continue: "-||" });
  });
});

describe("WikiRequestService.queryPagesByIds", () => {
  const rev = (revid: number, content: string) => ({
    revid,
    timestamp: "2026-12-01T00:00:00Z",
    slots: { main: { content } },
  });

  it("follows continue until every page has its revision", async () => {
    const { service, calls } = makeService((params) => {
      if (!params.rvcontinue) {
        return {
          data: {
            continue: { rvcontinue: "2|123", continue: "||info" },
            query: {
              pages: [
                { pageid: 1, ns: 828, title: "Module:Big", revisions: [rev(11, "big source")] },
                { pageid: 2, ns: 828, title: "Module:Overflow" },
              ],
            },
          },
        };
      }
      return {
        data: {
          batchcomplete: true,
          query: {
            pages: [
              { pageid: 1, ns: 828, title: "Module:Big" },
              { pageid: 2, ns: 828, title: "Module:Overflow", revisions: [rev(22, "overflow")] },
            ],
          },
        },
      };
    });

    const result = await service.queryPagesByIds([1, 2]);

    expect(calls).toHaveLength(2);
    expect(calls[0]).toMatchObject({
      pageids: "1|2",
      prop: "revisions|info",
      rvprop: "content|ids|timestamp",
      rvslots: "main",
    });
    expect(calls[0]).not.toHaveProperty("rdlimit");
    expect(calls[0]).not.toHaveProperty("inprop");
    expect(calls[1]).toMatchObject({ rvcontinue: "2|123", continue: "||info", pageids: "1|2" });
    expect(result.pages.map((p) => [p.pageid, p.revid, p.rawContent])).toEqual([
      [1, 11, "big source"],
      [2, 22, "overflow"],
    ]);
    expect(result.missing).toEqual([]);
    expect(result.failed).toEqual([]);
  });

  it("reports missing pages separately", async () => {
    const { service } = makeService(() => ({
      data: {
        query: {
          pages: [
            { pageid: 1, ns: 0, title: "Alive", revisions: [rev(5, "x")] },
            { pageid: 2, missing: true },
          ],
        },
      },
    }));

    const result = await service.queryPagesByIds([1, 2]);

    expect(result.pages.map((p) => p.pageid)).toEqual([1]);
    expect(result.missing).toEqual([2]);
  });

  it("re-queues ids absent from the response, then reports them as failed", async () => {
    const { service, calls } = makeService((params) => {
      const ids = params.pageids.split("|").map(Number);
      // Page 3 shows up on its second request; page 4 never does.
      const pages = ids
        .filter((id) => id !== 4 && !(id === 3 && calls.length === 1))
        .map((id) => ({ pageid: id, ns: 0, title: `P${id}`, revisions: [rev(id, `c${id}`)] }));
      return { data: { query: { pages } } };
    });

    const result = await service.queryPagesByIds([1, 2, 3, 4]);

    expect(result.pages.map((p) => p.pageid).sort()).toEqual([1, 2, 3]);
    expect(result.failed).toEqual([4]);
    // 1 initial batch + 2 re-queues (page 3 recovered on the first).
    expect(calls.map((c) => c.pageids)).toEqual(["1|2|3|4", "3|4", "4"]);
  });

  it("throws (rather than returning 0 pages) on an API error", async () => {
    const { service } = makeService(() => ({
      data: { error: { code: "readonly", info: "The wiki is in read-only mode" } },
    }));
    await expect(service.queryPagesByIds([1])).rejects.toBeInstanceOf(WikiApiError);
  });
});

describe("WikiRequestService.queryChangedPagesSince", () => {
  it("uses rctoponly + rcnamespace and merges continue", async () => {
    const { service, calls } = makeService((params) =>
      params.rccontinue
        ? { data: { query: { recentchanges: [{ pageid: 2, revid: 20 }] } } }
        : {
            data: {
              continue: { rccontinue: "20261201|5", continue: "-||" },
              query: { recentchanges: [{ pageid: 1, revid: 10 }] },
            },
          },
    );

    const changed = await service.queryChangedPagesSince(
      new Date("2026-12-01T00:00:00Z"),
      [0, 112],
    );

    expect([...changed]).toEqual([
      [1, 10],
      [2, 20],
    ]);
    expect(calls[0]).toMatchObject({
      list: "recentchanges",
      rctoponly: "1",
      rcnamespace: "0|112",
      rcstart: "2026-12-01T00:00:00.000Z",
    });
    expect(calls[1]).toMatchObject({ rccontinue: "20261201|5", continue: "-||" });
  });
});

describe("WikiRequestService.queryRedirectPairs", () => {
  it("resolves generator redirects to {from, to, toPageId}", async () => {
    const { service, calls } = makeService(() => ({
      data: {
        query: {
          redirects: [
            { from: "Whip", to: "Abyssal whip" },
            { from: "User:Foo/whip", to: "Abyssal whip" },
            { from: "Broken", to: "Nowhere" },
          ],
          pages: [
            { pageid: 4151, ns: 0, title: "Abyssal whip" },
            { ns: 0, title: "Nowhere", missing: true },
          ],
        },
      },
    }));

    const pairs = await service.queryRedirectPairs(0);

    expect(calls[0]).toMatchObject({
      generator: "allredirects",
      garnamespace: "0",
      garlimit: "max",
      redirects: "1",
    });
    expect(pairs).toEqual([
      { from: "Whip", to: "Abyssal whip", toPageId: 4151 },
      { from: "User:Foo/whip", to: "Abyssal whip", toPageId: 4151 },
    ]);
  });
});

describe("WikiRequestService.queryModulePages", () => {
  it("lists modules with their lastrevid via the allpages generator", async () => {
    const { service, calls } = makeService(() => ({
      data: {
        query: {
          pages: [
            { pageid: 1, ns: 828, title: "Module:A", lastrevid: 100 },
            { pageid: 2, ns: 828, title: "Module:B", lastrevid: 200 },
          ],
        },
      },
    }));

    const modules = await service.queryModulePages();

    expect(calls[0]).toMatchObject({
      generator: "allpages",
      gapnamespace: "828",
      gaplimit: "max",
      prop: "info",
    });
    expect(modules).toEqual([
      { pageid: 1, title: "Module:A", lastrevid: 100 },
      { pageid: 2, title: "Module:B", lastrevid: 200 },
    ]);
  });
});
