import { Injectable, Logger } from "@nestjs/common";
import axios, { AxiosInstance, AxiosRequestConfig } from "axios";
import http from "http";
import https from "https";

export interface ApiQueryBase {
  batchcomplete: string;
  continue: {
    continue: string;
  };
  limits: unknown;
  query: unknown;
}

export interface CategorySearch extends ApiQueryBase {
  continue: {
    cmcontinue: string;
    continue: string;
    eicontinue: string;
  };
  limits: {
    categorymembers: number;
  };
  query: {
    categorymembers: WikiPageSlim[];
  };
}

export interface PageSearch extends ApiQueryBase {
  continue: {
    apcontinue: string;
    continue: string;
    eicontinue: string;
  };
  limits: {
    allpages: number;
  };
  query: {
    allpages: WikiPageSlim[];
  };
}

export interface ParsePage {
  parse: WikiPageWithContent;
}

export interface WikiPageWithContent {
  pagename: string;
  title: string;
  pageid: number;
  revid: number;
  // Html
  content: string;
  // Mediawiki text
  rawContent: string;
  displaytitle: string;
  redirects?: string[];
  properties: { name: string; value: string }[];
}

export type WikiPageSlim = Pick<WikiPageWithContent, "pageid" | "title" | "redirects">;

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
  pageid: number;
  ns: number;
  title: string;
  pagename?: string;
  displaytitle?: string;
  missing?: boolean;
  invalid?: boolean;
  revisions?: WikiPageQueryRevision[];
  properties?: { name: string; "*": string }[];
  redirects?: { pageid: number; ns: number; title: string }[];
}

interface WikiPageQueryResponse {
  batchcomplete?: string;
  continue?: Record<string, string>;
  query?: { pages: WikiPageQueryPage[] };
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
const MAX_RETRIES = 4;
// MediaWiki allows up to 50 pageids per request for anonymous/bot users
// without the `max` limit; this is a safe hard cap.
const MAX_PAGEIDS_PER_REQUEST = 50;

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
        await new Promise((r) => setTimeout(r, wait));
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

  /**
   * Send a request through the throttled axios instance with retry/backoff
   * for transient failures (429, 5xx, ECONNABORTED). Retries re-enter
   * `schedule`, so they also respect the 1s global throttle.
   */
  private async send<T>(config: AxiosRequestConfig): Promise<T> {
    let attempt = 0;
    // eslint-disable-next-line no-constant-condition
    while (true) {
      try {
        const response = await this.schedule(() => this.client.request<T>(config));
        return response.data;
      } catch (error) {
        const status = (error as any)?.response?.status as number | undefined;
        const code = (error as any)?.code as string | undefined;
        const retryable =
          status === 429 ||
          (typeof status === "number" && status >= 500 && status <= 599) ||
          code === "ECONNABORTED" ||
          code === "ETIMEDOUT";

        if (!retryable || attempt >= MAX_RETRIES) {
          throw error;
        }

        const retryAfterHeader = (error as any)?.response?.headers?.["retry-after"];
        const backoffMs = retryAfterHeader
          ? Number(retryAfterHeader) * 1000
          : Math.min(30_000, 500 * 2 ** attempt);
        this.logger.warn(
          `Wiki request failed (status=${status ?? code}, url=${
            config.url ?? API_PATH
          }); retrying in ${backoffMs}ms (attempt ${attempt + 1}/${MAX_RETRIES})`,
        );
        await new Promise((r) => setTimeout(r, backoffMs));
        attempt += 1;
      }
    }
  }

  /**
   * Generic MediaWiki `action=query` / `action=parse` caller.
   * Returns `undefined` if the request fails after all retries (preserves the
   * historical lenient contract used by callers).
   */
  public async query<T>(
    params: { action: string } & Record<string, string>,
  ): Promise<T | undefined> {
    try {
      return await this.send<T>({
        url: API_PATH,
        method: "GET",
        params,
      });
    } catch (e) {
      this.logger.error(e);
      return undefined;
    }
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
   * POST arbitrary data (e.g. multipart form data for Special:Export) to a
   * wiki path. Same throttle / retry / User-Agent pipeline as everything else.
   * Returns the raw response body (string/Buffer depending on endpoint).
   */
  public async post<T = unknown>(
    path: string,
    data: unknown,
    headers: Record<string, string> = {},
  ): Promise<T | undefined> {
    try {
      return await this.send<T>({
        url: path.startsWith("/") ? path : `/${path}`,
        method: "POST",
        data,
        headers,
        transformResponse: (d) => d as T,
      });
    } catch (e) {
      this.logger.error(`POST ${path} failed`, e);
      return undefined;
    }
  }

  public async queryAllPagesPromise<T>(
    paginationKey: "cmcontinue" | "apcontinue" | "eicontinue" | "rdcontinue",
    resultKey: "categorymembers" | "allpages" | "embeddedin" | "pages",
    params: { action: string } & Record<string, string>,
  ) {
    const result: T[] = [];
    const query = this.queryAllPages<T>(paginationKey, resultKey, params);
    for await (const value of query) {
      if (!value) continue;
      if (Array.isArray(value)) {
        result.push(...value);
      } else if (resultKey === "pages") {
        // paginated query.pages is an object map in v1 format
        result.push(...(Object.values(value as object) as T[]));
      } else {
        result.push(value as T);
      }
    }
    return result;
  }

  public queryAllPages = async function* <T>(
    this: WikiRequestService,
    paginationKey: "cmcontinue" | "apcontinue" | "eicontinue" | "rdcontinue",
    resultKey: "categorymembers" | "allpages" | "embeddedin" | "pages",
    params: { action: string } & Record<string, string>,
  ): AsyncGenerator<T[]> {
    let next: string | undefined = undefined;
    let hasNext = true;
    let i = 0;
    do {
      if (i++ % 10 === 0) {
        this.logger.log(`Querying pages: ${i - 1}`);
      }
      // Only include the pagination key when we actually have a token.
      // MediaWiki's `embeddedin` (eicontinue) rejects an empty-string
      // continue with `badcontinue`, returning an empty result — which is
      // why template-transclusion page lists (locations, recipes, NPCs,
      // scenery, quests, activities, music, item spawns) came back empty.
      // `categorymembers` and `allpages` happen to tolerate the empty
      // value, which is why item/shop/monster/prayer/spell dumps worked.
      const requestParams: { action: string } & Record<string, string> = {
        ...params,
      };
      if (next !== undefined) {
        requestParams[paginationKey] = next;
      }
      const response = await this.send<PageSearch & CategorySearch>({
        url: API_PATH,
        method: "GET",
        params: requestParams,
      });

      const err = (
        response as unknown as {
          error?: { code?: string; info?: string };
        }
      ).error;
      if (err) {
        throw new Error(`Wiki API error: ${err.info ?? err.code}`);
      }

      next = response.continue?.[paginationKey] as string | undefined;
      hasNext = Boolean(next);
      const values = response.query?.[resultKey] as T[] | undefined;
      yield values ?? [];
    } while (hasNext);
    this.logger.log("Done!");
  };

  /**
   * Batched page fetch.
   *
   * Replaces the old pattern of calling `action=parse&pageid=X` once per page.
   * Uses `action=query&pageids=A|B|...` (up to {@link MAX_PAGEIDS_PER_REQUEST}
   * ids per request) to pull wikitext, revid, properties, display title and
   * redirects in one shot. Reduces request count by up to 50x and folds the
   * per-page redirect lookup into the same call.
   *
   * Note: rendered HTML (`WikiPageWithContent.content`) is intentionally NOT
   * fetched here — `action=parse` is the only MediaWiki endpoint that returns
   * rendered HTML and it does not support batching. Use {@link dumpWikiPageById}
   * for the rare pages that need HTML.
   */
  public async queryPagesByIds(pageIds: number[]): Promise<WikiPageWithContent[]> {
    const results: WikiPageWithContent[] = [];
    for (let i = 0; i < pageIds.length; i += MAX_PAGEIDS_PER_REQUEST) {
      const chunk = pageIds.slice(i, i + MAX_PAGEIDS_PER_REQUEST);
      const data = await this.send<WikiPageQueryResponse>({
        url: API_PATH,
        method: "GET",
        params: {
          action: "query",
          format: "json",
          formatversion: "2",
          pageids: chunk.join("|"),
          prop: "revisions|properties|info|redirects",
          rvprop: "content|ids|timestamp",
          rvslots: "main",
          inprop: "displaytitle|url",
          rdlimit: "max",
        },
      });

      const pages = data.query?.pages ?? [];
      for (const page of pages) {
        if (page.missing || page.invalid || !page.revisions?.length) {
          continue;
        }
        const rev = page.revisions[0];
        const rawContent = rev?.slots?.main?.content ?? rev?.content ?? "";

        const cleanTitle = (page.displaytitle || page.title || "")
          .replaceAll(/<.*?>/g, "")
          .replace(/&#(\d+);/g, (_match, dec) => String.fromCharCode(dec));

        results.push({
          pageid: page.pageid,
          pagename: page.title,
          title: cleanTitle,
          displaytitle: cleanTitle,
          revid: rev?.revid ?? 0,
          redirects: (page.redirects ?? []).map((r) => r.title),
          properties: (page.properties ?? []).map((p) => ({
            name: p.name,
            value: p["*"],
          })),
          content: "",
          rawContent,
        });
      }
    }
    return results;
  }

  /**
   * Page IDs edited or created on the wiki since `since`, mapped to their
   * newest revision ID, via `list=recentchanges`. MediaWiki keeps ~30 days of
   * recent changes, so callers must fall back to a full refresh beyond that.
   */
  public async queryChangedPagesSince(since: Date): Promise<Map<number, number>> {
    const changed = new Map<number, number>();
    let next: string | undefined;
    do {
      const params: Record<string, string> = {
        action: "query",
        format: "json",
        formatversion: "2",
        list: "recentchanges",
        rcprop: "ids",
        rctype: "edit|new",
        rcdir: "newer",
        rcstart: since.toISOString(),
        rclimit: "max",
      };
      if (next) params.rccontinue = next;
      const data = await this.send<{
        error?: { code?: string; info?: string };
        continue?: { rccontinue?: string };
        query?: { recentchanges?: Array<{ pageid: number; revid: number }> };
      }>({ url: API_PATH, method: "GET", params });
      if (data.error) {
        throw new Error(`Wiki API error: ${data.error.info ?? data.error.code}`);
      }
      for (const rc of data.query?.recentchanges ?? []) {
        if (!rc.pageid || !rc.revid) continue;
        if ((changed.get(rc.pageid) ?? 0) < rc.revid) changed.set(rc.pageid, rc.revid);
      }
      next = data.continue?.rccontinue;
    } while (next);
    return changed;
  }

  /**
   * @deprecated Redirects are now returned inline by {@link queryPagesByIds}
  and by the batched pass in `PageListDumper.dumpRedirectList`. Kept for
  compatibility only.
   */
  public async getRedirectsToPage(pageId: number): Promise<string[]> {
    const params = {
      action: "query",
      format: "json",
      prop: "redirects",
      pageids: pageId,
      rdlimit: "500",
    };

    const data = await this.send<{
      continue?: unknown;
      query?: {
        pages?: {
          [pageId: string]: {
            pageid: number;
            redirects?: { pageid: number; title: string }[];
          };
        };
      };
    }>({
      url: API_PATH,
      method: "GET",
      params,
    });

    return data?.query?.pages?.[String(pageId)]?.redirects?.map((r) => r.title) ?? [];
  }
}
