import { Injectable, Logger } from "@nestjs/common";
import axios, { AxiosInstance, AxiosRequestConfig } from "axios";
import http from "http";
import https from "https";

/** MediaWiki `continue` object: merge it whole into the next request. */
export type ApiContinue = Record<string, string>;

export interface ApiQueryBase {
  batchcomplete?: boolean | string;
  continue?: ApiContinue;
  limits?: unknown;
  query?: unknown;
}

export interface WikiPageWithContent {
  pagename: string;
  title: string;
  pageid: number;
  revid: number;
  // Html (never fetched by the batched query; kept for the stored JSON shape)
  content: string;
  // Mediawiki text
  rawContent: string;
  displaytitle: string;
  redirects?: string[];
  properties?: { name: string; value: string }[];
}

export type WikiPageSlim = Pick<WikiPageWithContent, "pageid" | "title" | "redirects">;

/** Result of {@link WikiRequestService.queryPagesByIds}. */
export interface PagesByIdsResult {
  /** Pages whose latest revision was fetched. */
  pages: WikiPageWithContent[];
  /** Requested ids the wiki reports as `missing` (deleted / never existed). */
  missing: number[];
  /** Requested ids that never came back, even after re-queueing. */
  failed: number[];
}

/** A `{from, to}` redirect pair resolved to the target's page id. */
export interface RedirectPair {
  from: string;
  to: string;
  toPageId: number;
}

/** Module page metadata from the `allpages` generator with `prop=info`. */
export interface ModulePageInfo {
  pageid: number;
  title: string;
  lastrevid: number;
}

interface WikiPageQueryRevision {
  revid?: number;
  parentid?: number;
  timestamp?: string;
  slots?: {
    main?: { content?: string };
  };
  content?: string;
}

interface WikiPageQueryPage {
  pageid?: number;
  ns: number;
  title: string;
  missing?: boolean;
  invalid?: boolean;
  lastrevid?: number;
  revisions?: WikiPageQueryRevision[];
}

interface WikiPageQueryResponse extends ApiQueryBase {
  query?: {
    pages?: WikiPageQueryPage[];
    redirects?: Array<{ from: string; to: string; tofragment?: string }>;
  };
}

/**
 * MediaWiki reported an `error` object (often with HTTP 200). `maxlag` and
 * `ratelimited` are retried by {@link WikiRequestService}; anything else is
 * thrown to the caller.
 */
export class WikiApiError extends Error {
  constructor(
    public readonly code: string,
    public readonly info?: string,
  ) {
    super(`Wiki API error: ${info ?? code} (${code})`);
    this.name = "WikiApiError";
  }
}

const DEFAULT_WIKI_ORIGIN = "https://oldschool.runescape.wiki";
const API_PATH = "/api.php";
/** Contact used in the User-Agent when `DISCORD_USERNAME` is unset. */
export const DEFAULT_UA_CONTACT = "Anyny0 - antony@osrs.cloud";
const REPO_URL = "https://github.com/Flipping-Utilities/parsed-osrs";
/** The wiki asks for at most one request per second. */
const MIN_REQUEST_INTERVAL_MS = 1000;
/**
 * Clamp a configured interval to at least {@link MIN_REQUEST_INTERVAL_MS};
 * `0`, `NaN` or garbage must never disable the throttle.
 */
export function resolveRequestIntervalMs(raw: string | undefined): number {
  return Math.max(MIN_REQUEST_INTERVAL_MS, Number(raw) || MIN_REQUEST_INTERVAL_MS);
}
/**
 * Minimum delay between two outgoing wiki requests, in milliseconds.
 * Override at runtime with the `WIKI_REQUEST_INTERVAL_MS` environment variable
 * (values below 1000 are clamped to 1000).
 */
const REQUEST_INTERVAL_MS = resolveRequestIntervalMs(process.env.WIKI_REQUEST_INTERVAL_MS);
const REQUEST_TIMEOUT_MS = 30_000;
const MAX_ATTEMPTS = 8;
// MediaWiki allows up to 50 pageids per request for anonymous/bot users
// without the `max` limit; this is a safe hard cap.
const MAX_PAGEIDS_PER_REQUEST = 50;
/** Upper bound for any single retry wait, Retry-After included. */
const MAX_RETRY_DELAY_MS = 5 * 60_000;
const BASE_BACKOFF_MS = 1000;
/**
 * Sent as `maxlag` on every api.php request: when replica lag exceeds this
 * many seconds the wiki answers `error.code=maxlag` and we back off.
 */
const MAXLAG_SECONDS = "5";
/** API error codes (returned with HTTP 200) that are worth retrying. */
const RETRYABLE_API_ERRORS = new Set(["maxlag", "ratelimited"]);
/** Network error codes that are worth retrying. */
const RETRYABLE_NETWORK_CODES = new Set([
  "ECONNABORTED",
  "ECONNRESET",
  "ECONNREFUSED",
  "ETIMEDOUT",
  "EAI_AGAIN",
  "EPIPE",
  "ERR_NETWORK",
]);
/** How many times an id absent from a batch response is re-queued. */
const MAX_PAGE_REQUEUES = 2;

/**
 * Parse a `Retry-After` header (delta-seconds or an HTTP-date) into
 * milliseconds. Returns `undefined` when absent or unparseable.
 */
export function parseRetryAfter(header: unknown, now: number = Date.now()): number | undefined {
  if (header === undefined || header === null) return undefined;
  const value = String(header).trim();
  if (value === "") return undefined;
  if (/^\d+(\.\d+)?$/.test(value)) return Number(value) * 1000;
  const date = Date.parse(value);
  if (Number.isNaN(date)) return undefined;
  return Math.max(0, date - now);
}

/**
 * Delay before retry number `attempt` (0-based). A server-provided
 * `Retry-After` wins (plus up to 1s jitter); otherwise exponential backoff
 * from {@link BASE_BACKOFF_MS} with "equal jitter" (50-100% of the step).
 * Always capped at {@link MAX_RETRY_DELAY_MS}.
 */
export function computeRetryDelayMs(
  attempt: number,
  retryAfterMs: number | undefined,
  random: () => number = Math.random,
): number {
  if (retryAfterMs !== undefined) {
    return Math.min(MAX_RETRY_DELAY_MS, retryAfterMs + Math.floor(random() * 1000));
  }
  const step = Math.min(MAX_RETRY_DELAY_MS, BASE_BACKOFF_MS * 2 ** attempt);
  return Math.min(MAX_RETRY_DELAY_MS, Math.floor(step / 2 + (random() * step) / 2));
}

/** True for transport-level failures worth retrying (429, 5xx, resets...). */
export function isRetryableHttpError(error: unknown): boolean {
  const err = error as { response?: { status?: number }; code?: string; message?: string };
  const status = err?.response?.status;
  if (status === 429 || (typeof status === "number" && status >= 500 && status <= 599)) {
    return true;
  }
  if (err?.code && RETRYABLE_NETWORK_CODES.has(err.code)) return true;
  return /socket hang up/i.test(err?.message ?? "");
}

/** The `error` object of a MediaWiki JSON response, if any. */
function getApiError(data: unknown): { code: string; info?: string } | undefined {
  if (!data || typeof data !== "object") return undefined;
  const error = (data as { error?: { code?: unknown; info?: unknown } }).error;
  if (!error || typeof error !== "object") return undefined;
  return {
    code: typeof error.code === "string" ? error.code : "unknown",
    info: typeof error.info === "string" ? error.info : undefined,
  };
}

function cleanDisplayTitle(title: string): string {
  return title
    .replaceAll(/<.*?>/g, "")
    .replace(/&#(\d+);/g, (_match, dec) => String.fromCharCode(Number(dec)));
}

/**
 * All wiki-bound HTTP traffic goes through this service.
 *
 * Every request is serialized through a single promise chain so that at least
 * {@link REQUEST_INTERVAL_MS} separates two requests, no matter who initiates
 * them or from where. On top of that, transient failures (429, 5xx, timeouts)
 * are retried with exponential backoff, the underlying axios instance keeps
 * connections alive, and the User-Agent is derived centrally from
 * `DISCORD_USERNAME`.
 *
 * The wiki origin is passed to the constructor (defaulting to the OSRS wiki)
 * so a per-game subclass can target a different MediaWiki instance (e.g. the
 * RS3 wiki at `https://runescape.wiki`) without otherwise touching this class.
 */
@Injectable()
export class WikiRequestService {
  private logger: Logger = new Logger(WikiRequestService.name);

  public readonly baseUrl: string;

  /**
   * Process-wide throttle chain. Every scheduled request appends itself to
   * this promise so requests execute strictly one-after-another with at least
   * {@link REQUEST_INTERVAL_MS} between them.
   */
  private static throttleChain: Promise<unknown> = Promise.resolve();
  private static lastRequestAt = 0;

  private readonly client: AxiosInstance;

  constructor() {
    const wikiOrigin = this.resolveWikiOrigin();
    const userAgentLabel = this.resolveUserAgentLabel();
    this.baseUrl = `${wikiOrigin}${API_PATH}`;
    this.client = axios.create({
      baseURL: wikiOrigin,
      timeout: REQUEST_TIMEOUT_MS,
      maxRedirects: 5,
      httpAgent: new http.Agent({ keepAlive: true }),
      httpsAgent: new https.Agent({ keepAlive: true }),
      headers: {
        "User-Agent": this.buildUserAgent(userAgentLabel),
      },
    });
  }

  /**
   * MediaWiki instance this service talks to. Subclasses override to target
   * a different wiki (e.g. the RS3 wiki at `https://runescape.wiki`).
   *
   * Implementation note: this is a method rather than a constructor arg so
   * that NestJS DI doesn't try to inject a `String` token — calling a virtual
   * method from the parent constructor still dispatches to the subclass's
   * override.
   */
  protected resolveWikiOrigin(): string {
    return DEFAULT_WIKI_ORIGIN;
  }

  protected resolveUserAgentLabel(): string {
    return "osrs";
  }

  /**
   * e.g. `parsed-osrs/1.0 (+https://github.com/Flipping-Utilities/parsed-osrs; Anyny0 - antony@osrs.cloud)`.
   * The label is the game (`osrs` / `rs3`); the contact is `DISCORD_USERNAME`
   * when set.
   */
  protected buildUserAgent(userAgentLabel: string): string {
    const contact = process.env.DISCORD_USERNAME?.trim() || DEFAULT_UA_CONTACT;
    return `parsed-${userAgentLabel}/1.0 (+${REPO_URL}; ${contact})`;
  }

  /**
   * Serialize a network operation through the global 1s throttle.
   * Returns a promise that resolves with the operation's result.
   */
  private schedule<T>(op: () => Promise<T>): Promise<T> {
    const run = WikiRequestService.throttleChain.then(async () => {
      const elapsed = Date.now() - WikiRequestService.lastRequestAt;
      const wait = Math.max(0, REQUEST_INTERVAL_MS - elapsed);
      if (wait > 0) {
        await this.sleep(wait);
      }
      // Stamp dispatch time BEFORE sending so that a failed request
      // (which throws below) still counts toward the throttle gap.
      WikiRequestService.lastRequestAt = Date.now();
      return op();
    });
    // Chain future requests behind this one. Errors are swallowed so a single
    // failure can never wedge the chain for everyone else.
    WikiRequestService.throttleChain = run.then(
      () => undefined,
      () => undefined,
    );
    return run;
  }

  /** Timer seam so tests can run the throttle and backoff instantly. */
  protected sleep(ms: number): Promise<void> {
    return new Promise((r) => setTimeout(r, ms));
  }

  /**
   * Send a request through the throttled axios instance with retry/backoff.
   *
   * Retried (up to {@link MAX_ATTEMPTS} attempts in total): HTTP 429 and 5xx,
   * network resets/timeouts/DNS failures, and MediaWiki `maxlag` /
   * `ratelimited` errors (which arrive as HTTP 200). `Retry-After` (seconds or
   * HTTP-date) is honoured, otherwise exponential backoff with jitter; every
   * wait is capped at 5 minutes. Retries re-enter `schedule`, so they also
   * respect the global throttle.
   *
   * Any other `error` object in a JSON body is thrown as {@link WikiApiError}.
   * Every api.php request carries `maxlag=5`.
   */
  private async send<T>(config: AxiosRequestConfig): Promise<T> {
    const finalConfig: AxiosRequestConfig =
      config.url === API_PATH
        ? { ...config, params: { maxlag: MAXLAG_SECONDS, ...config.params } }
        : config;
    const url = config.url ?? API_PATH;
    for (let attempt = 1; ; attempt++) {
      let response: { data: T; headers?: Record<string, unknown> };
      try {
        response = await this.schedule(() => this.client.request<T>(finalConfig));
      } catch (error) {
        if (!isRetryableHttpError(error) || attempt >= MAX_ATTEMPTS) throw error;
        const err = error as {
          response?: { status?: number; headers?: Record<string, unknown> };
          code?: string;
        };
        await this.backoff(
          attempt,
          `status=${err.response?.status ?? err.code ?? "network error"}`,
          url,
          parseRetryAfter(err.response?.headers?.["retry-after"]),
        );
        continue;
      }

      const apiError = getApiError(response.data);
      if (!apiError) return response.data;
      if (!RETRYABLE_API_ERRORS.has(apiError.code) || attempt >= MAX_ATTEMPTS) {
        throw new WikiApiError(apiError.code, apiError.info);
      }
      await this.backoff(
        attempt,
        `api error ${apiError.code}`,
        url,
        parseRetryAfter(response.headers?.["retry-after"]),
      );
    }
  }

  private async backoff(
    attempt: number,
    reason: string,
    url: string,
    retryAfterMs: number | undefined,
  ): Promise<void> {
    const delayMs = computeRetryDelayMs(attempt - 1, retryAfterMs);
    this.logger.warn(
      `Wiki request failed (${reason}, url=${url}); retrying in ${delayMs}ms ` +
        `(attempt ${attempt}/${MAX_ATTEMPTS})`,
    );
    await this.sleep(delayMs);
  }

  /**
   * Generic MediaWiki api.php caller. Throws on HTTP failure (after retries)
   * and on API `error` responses.
   */
  public async query<T>(params: { action: string } & Record<string, string>): Promise<T> {
    return this.send<T>({
      url: API_PATH,
      method: "GET",
      params,
    });
  }

  /**
   * Fetch the raw body of an arbitrary path on the wiki origin. Used for
   * `action=raw` module/route fetches (e.g. Module:GELimits/data.json,
   * Module:Foo source). Goes through the same throttle and retry pipeline.
   *
   * @param path     Wiki path beginning with `/` (e.g. `/w/index.php`).
   * @param params   Optional query params; serialized by axios which encodes
   *                 spaces as `%20` (not `+`), matching what MediaWiki expects.
   */
  public async getRawText(
    path: string,
    params?: Record<string, string>,
  ): Promise<string | undefined> {
    try {
      return await this.send<string>({
        url: path.startsWith("/") ? path : `/${path}`,
        method: "GET",
        params,
        responseType: "text",
        transformResponse: (d) => d,
      });
    } catch (e) {
      this.logger.error(`getRawText failed for ${path}`, e);
      return undefined;
    }
  }

  /**
   * Run an api.php request and follow `continue` until it is absent, merging
   * the whole `continue` object into the next request (the only form
   * MediaWiki guarantees to work, e.g. for generators combined with props).
   */
  public async *queryWithContinue<R extends ApiQueryBase>(
    params: Record<string, string>,
  ): AsyncGenerator<R> {
    let cont: ApiContinue | undefined;
    do {
      const response: R = await this.send<R>({
        url: API_PATH,
        method: "GET",
        params: { ...params, ...cont },
      });
      yield response;
      cont = response.continue;
    } while (cont);
  }

  public async queryAllPagesPromise<T>(
    resultKey: "categorymembers" | "allpages" | "embeddedin",
    params: { action: string } & Record<string, string>,
  ): Promise<T[]> {
    const result: T[] = [];
    for await (const values of this.queryAllPages<T>(resultKey, params)) {
      result.push(...values);
    }
    return result;
  }

  /** Yields each page of a `list=` query, following `continue`. */
  public async *queryAllPages<T>(
    resultKey: "categorymembers" | "allpages" | "embeddedin",
    params: { action: string } & Record<string, string>,
  ): AsyncGenerator<T[]> {
    let i = 0;
    for await (const response of this.queryWithContinue<ApiQueryBase>(params)) {
      if (i++ % 10 === 0) {
        this.logger.log(`Querying pages: ${i - 1}`);
      }
      const query = response.query as Record<string, T[] | undefined> | undefined;
      yield query?.[resultKey] ?? [];
    }
    this.logger.log("Done!");
  }

  /**
   * Batched page fetch: latest revision wikitext + revid for each id.
   *
   * Uses `action=query&pageids=A|B|...` (up to {@link MAX_PAGEIDS_PER_REQUEST}
   * ids per request, `prop=revisions|info`). When a batch exceeds the API's
   * result-size limit MediaWiki returns some pages without `revisions` plus a
   * `continue`; it is followed until every page has its revision. Ids that are
   * absent from the response are re-queued ({@link MAX_PAGE_REQUEUES} times)
   * and then reported in `failed`. Ids the wiki reports as missing are
   * reported in `missing` so callers can drop deleted pages.
   *
   * Rendered HTML (`content`) is not fetched.
   */
  public async queryPagesByIds(pageIds: number[]): Promise<PagesByIdsResult> {
    const result: PagesByIdsResult = { pages: [], missing: [], failed: [] };
    const queue = [...new Set(pageIds)];
    const requeues = new Map<number, number>();
    while (queue.length > 0) {
      const chunk = queue.splice(0, MAX_PAGEIDS_PER_REQUEST);
      const { pages, missing } = await this.fetchPageChunk(chunk);
      result.pages.push(...pages);
      result.missing.push(...missing);
      const seen = new Set([...pages.map((p) => p.pageid), ...missing]);
      for (const id of chunk) {
        if (seen.has(id)) continue;
        const n = (requeues.get(id) ?? 0) + 1;
        requeues.set(id, n);
        if (n > MAX_PAGE_REQUEUES) {
          result.failed.push(id);
        } else {
          queue.push(id);
        }
      }
    }
    if (result.failed.length > 0) {
      this.logger.error(
        `queryPagesByIds: ${result.failed.length} page(s) never came back after ` +
          `${MAX_PAGE_REQUEUES} re-queues: ${result.failed.slice(0, 20).join(", ")}`,
      );
    }
    return result;
  }

  /** One `pageids` batch, following `continue` and merging revisions per page. */
  private async fetchPageChunk(
    chunk: number[],
  ): Promise<{ pages: WikiPageWithContent[]; missing: number[] }> {
    const byId = new Map<number, { title: string; rev?: WikiPageQueryRevision }>();
    const missing = new Set<number>();
    let requests = 0;
    for await (const data of this.queryWithContinue<WikiPageQueryResponse>({
      action: "query",
      format: "json",
      formatversion: "2",
      pageids: chunk.join("|"),
      prop: "revisions|info",
      rvprop: "content|ids|timestamp",
      rvslots: "main",
    })) {
      for (const page of data.query?.pages ?? []) {
        if (page.pageid === undefined) continue;
        if (page.missing || page.invalid) {
          missing.add(page.pageid);
          continue;
        }
        const entry = byId.get(page.pageid) ?? { title: page.title };
        if (page.revisions?.length) entry.rev = page.revisions[0];
        byId.set(page.pageid, entry);
      }
      // Each continuation adds at least one page's revision, so a batch of
      // N ids can never legitimately need more than N + 1 requests.
      if (++requests > chunk.length + 1) {
        throw new Error(`queryPagesByIds: continue did not terminate for ${chunk.length} ids`);
      }
    }

    const pages: WikiPageWithContent[] = [];
    for (const [pageid, { title, rev }] of byId) {
      if (!rev) continue; // absent: re-queued by the caller
      const cleanTitle = cleanDisplayTitle(title);
      pages.push({
        pageid,
        pagename: title,
        title: cleanTitle,
        displaytitle: cleanTitle,
        revid: rev.revid ?? 0,
        content: "",
        rawContent: rev.slots?.main?.content ?? rev.content ?? "",
      });
    }
    return { pages, missing: [...missing] };
  }

  /**
   * Latest revision id of each page edited or created on the wiki since
   * `since`, via `list=recentchanges&rctoponly=1` (only the newest revision of
   * each page is listed, which is all we need). `namespaces` restricts the
   * query to the namespaces the DB tracks. MediaWiki keeps ~30 days of recent
   * changes, so callers must fall back to a full refresh beyond that.
   */
  public async queryChangedPagesSince(
    since: Date,
    namespaces?: number[],
  ): Promise<Map<number, number>> {
    const changed = new Map<number, number>();
    const params: Record<string, string> = {
      action: "query",
      format: "json",
      formatversion: "2",
      list: "recentchanges",
      rcprop: "ids",
      rctype: "edit|new",
      rctoponly: "1",
      rcdir: "newer",
      rcstart: since.toISOString(),
      rclimit: "max",
    };
    if (namespaces?.length) params.rcnamespace = namespaces.join("|");
    for await (const data of this.queryWithContinue<
      ApiQueryBase & { query?: { recentchanges?: Array<{ pageid: number; revid: number }> } }
    >(params)) {
      for (const rc of data.query?.recentchanges ?? []) {
        if (!rc.pageid || !rc.revid) continue;
        if ((changed.get(rc.pageid) ?? 0) < rc.revid) changed.set(rc.pageid, rc.revid);
      }
    }
    return changed;
  }

  /**
   * Every redirect (from any namespace) whose target is in `namespace`, as
   * `{from, to, toPageId}` pairs. `generator=allredirects` yields the redirect
   * pages themselves and `redirects=1` resolves them, so one request returns
   * up to 500 pairs instead of one request per 50 target pages. Redirects to
   * pages that don't exist are dropped.
   */
  public async queryRedirectPairs(namespace: number): Promise<RedirectPair[]> {
    const pairs = new Map<string, RedirectPair>();
    let i = 0;
    for await (const data of this.queryWithContinue<WikiPageQueryResponse>({
      action: "query",
      format: "json",
      formatversion: "2",
      generator: "allredirects",
      garnamespace: String(namespace),
      garprop: "ids",
      garlimit: "max",
      redirects: "1",
    })) {
      if (i++ % 20 === 0) this.logger.log(`Querying redirects (ns ${namespace}): ${i - 1}`);
      const idByTitle = new Map<string, number>();
      for (const page of data.query?.pages ?? []) {
        if (page.pageid !== undefined && !page.missing) idByTitle.set(page.title, page.pageid);
      }
      for (const r of data.query?.redirects ?? []) {
        const toPageId = idByTitle.get(r.to);
        if (toPageId === undefined) continue;
        pairs.set(`${r.from}\u0000${toPageId}`, { from: r.from, to: r.to, toPageId });
      }
    }
    return [...pairs.values()];
  }

  /**
   * Every non-redirect page in the Module: namespace with its latest revision
   * id (`generator=allpages&prop=info`, 500 per request, no content).
   */
  public async queryModulePages(namespace = 828): Promise<ModulePageInfo[]> {
    const modules: ModulePageInfo[] = [];
    for await (const data of this.queryWithContinue<WikiPageQueryResponse>({
      action: "query",
      format: "json",
      formatversion: "2",
      generator: "allpages",
      gapnamespace: String(namespace),
      gapfilterredir: "nonredirects",
      gaplimit: "max",
      prop: "info",
    })) {
      for (const page of data.query?.pages ?? []) {
        if (page.pageid === undefined || page.missing || !page.lastrevid) continue;
        modules.push({ pageid: page.pageid, title: page.title, lastrevid: page.lastrevid });
      }
    }
    return modules;
  }
}
