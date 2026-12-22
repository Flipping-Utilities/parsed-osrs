import { Injectable, Logger } from "@nestjs/common";
import { and, eq, gt, inArray, isNotNull } from "drizzle-orm";
import { existsSync, readFileSync } from "fs";
import * as osrsPaths from "../../constants/paths";
import { PageTags } from "../../constants/tags";
import { SKILL_INFO_TEMPLATE_PATTERN } from "../../constants/skills";
import { DatabaseService } from "../database/database.service";
import { PageTag, WikiPage } from "../database/schema";
import { safeWriteFileSync } from "../../utils/safe-write";
import { RedirectPair, WikiPageSlim, WikiRequestService } from "../wiki/wikiRequest.service";

// Number of UPDATE statements per drizzle `db.batch()` call. SQLite has a
// hard limit on SQL variables per statement (999 by default, 32766 with
// SQLITE_MAX_VARIABLE_NUMBER); chunking well below that keeps transactions
// short and avoids holding a write lock for seconds at a time.
const REDIRECT_DB_BATCH_SIZE = 1000;

// SQLite's default limit is 999 bound variables per statement.
const ID_CHUNK = 500;

/**
 * Tags are only pruned when a freshly fetched list has at least this share
 * of the pages currently tagged, so a truncated listing can't wipe a tag.
 */
const MIN_LIST_SHARE_FOR_TAG_PRUNE = 0.8;

/**
 * Aliases are only rebuilt when the redirect sweep found at least this share
 * of the aliases currently stored.
 */
const MIN_ALIAS_SHARE_FOR_REBUILD = 0.5;

/** The page-list output files a dumper writes (OSRS or RS3 paths module). */
export type PageListPaths = Pick<
  typeof osrsPaths,
  | "WIKI_PAGE_LIST"
  | "ALL_ITEM_PAGE_LIST"
  | "ALL_ITEM_SPAWNS_PAGE_LIST"
  | "ALL_MONSTERS_PAGE_LIST"
  | "ALL_NEWS_PAGE_LIST"
  | "ALL_PRAYERS_PAGE_LIST"
  | "ALL_RECIPES_PAGE_LIST"
  | "ALL_SETS_PAGE_LIST"
  | "ALL_SHOPS_PAGE_LIST"
  | "ALL_SPELLS_PAGE_LIST"
  | "ALL_LOCATIONS_PAGE_LIST"
  | "ALL_NPCS_PAGE_LIST"
  | "ALL_SCENERY_PAGE_LIST"
  | "ALL_QUESTS_PAGE_LIST"
  | "ALL_QUEST_GUIDES_PAGE_LIST"
  | "ALL_ACTIVITIES_PAGE_LIST"
  | "ALL_MUSIC_PAGE_LIST"
  | "GE_ITEM_PAGE_LIST"
>;

/** The few wiki-structure values that differ between OSRS and RS3. */
export interface PageListGameConfig {
  /** Category listing every monster page. */
  monstersCategory: string;
  /** Namespace of the `Update:` newsposts. */
  newsNamespace: number;
  /** Template transcluded by every recipe. */
  recipeTemplate: string;
}

export const OSRS_PAGE_LIST_CONFIG: PageListGameConfig = {
  monstersCategory: "Monsters",
  newsNamespace: 112,
  recipeTemplate: "Recipe",
};

/**
 * Pure helper: given every DB page row and every `{from, to}` redirect pair
 * from the wiki, return the pages whose `aliases` need writing.
 *
 * Aliases are rebuilt from scratch: a page's aliases are exactly the
 * redirects that currently point at it, so deleted or retargeted redirects
 * disappear. Aliases that are still valid keep their stored order and new
 * ones are appended, so unchanged pages produce identical arrays and are
 * skipped (delta skip). Pairs targeting pages not in `pages` are ignored.
 *
 * @returns Array of `{ id, aliases }` for every page whose aliases changed.
 */
export function rebuildAliases(
  pages: Array<{ id: number; aliases?: string[] | null }>,
  pairs: Array<Pick<RedirectPair, "from" | "toPageId">>,
): Array<{ id: number; aliases: string[] }> {
  const incoming = new Map<number, Set<string>>();
  for (const pair of pairs) {
    let set = incoming.get(pair.toPageId);
    if (!set) incoming.set(pair.toPageId, (set = new Set()));
    set.add(pair.from);
  }

  const result: Array<{ id: number; aliases: string[] }> = [];
  for (const page of pages) {
    const current = page.aliases ?? [];
    const wanted = incoming.get(page.id) ?? new Set<string>();
    const kept = current.filter((a, i) => wanted.has(a) && current.indexOf(a) === i);
    const keptSet = new Set(kept);
    const next = [...kept, ...[...wanted].filter((a) => !keptSet.has(a))];
    const changed = next.length !== current.length || next.some((a, i) => a !== current[i]);
    if (changed) result.push({ id: page.id, aliases: next });
  }
  return result;
}

/**
 * Fetches page lists (categories, template transclusions, namespaces) from
 * the wiki, registers the pages in `wiki_page` and tags them in `page_tag`.
 *
 * The RS3 pipeline uses the {@link Rs3PageListDumper} subclass, which only
 * swaps the wiki client, the database, the output paths and
 * {@link PageListGameConfig}.
 */
@Injectable()
export class PageListDumper {
  protected logger = new Logger(this.constructor.name);
  private db: ReturnType<DatabaseService["getDb"]>;

  constructor(
    private readonly wikiRequestService: WikiRequestService,
    private readonly databaseService: DatabaseService,
  ) {
    this.db = this.databaseService.getDb();
  }

  protected get paths(): PageListPaths {
    return osrsPaths;
  }

  protected get game(): PageListGameConfig {
    return OSRS_PAGE_LIST_CONFIG;
  }

  /**
   * Dumps all of the wiki page name + ids
   */
  async fetchWikiPageList(): Promise<WikiPageSlim[]> {
    const properties = {
      action: "query",
      list: "allpages",
      aplimit: "max",
      format: "json",
      apfilterredir: "nonredirects",
      apminsize: "5",
    };

    const pages = await this.wikiRequestService.queryAllPagesPromise<WikiPageSlim>(
      "allpages",
      properties,
    );
    // Wiki responses have 'ns' property, remove it
    return pages.map((p) => ({
      pageid: p.pageid,
      title: p.title,
      redirects: [],
    }));
  }

  /**
   * Writes the page list to the disk
   */
  async dumpWikiPageList(): Promise<void> {
    const pages = await this.fetchWikiPageList();
    // const [page] = pages;
    // await this.db
    //   .insert(WikiPage)
    //   .values({ id: page.pageid, title: page.title })
    //   .onConflictDoUpdate({ target: WikiPage.id, set: { title: page.title } });
    await this.saveFile(this.paths.WIKI_PAGE_LIST, pages);
  }

  /**
   * Fetches every mainspace article (ns=0, non-redirects) via `list=allpages`
   * — the complete article corpus rather than only the pages reachable from
   * the category/template lists below.
   */
  async fetchAllMainPagesList(): Promise<WikiPageSlim[]> {
    const pages = await this.wikiRequestService.queryAllPagesPromise<WikiPageSlim>("allpages", {
      action: "query",
      list: "allpages",
      aplimit: "max",
      format: "json",
      apnamespace: "0",
      apfilterredir: "nonredirects",
      apminsize: "5",
    });
    return pages.map((p) => ({ pageid: p.pageid, title: p.title, redirects: [] }));
  }

  /**
   * Registers every mainspace article as a `wiki_page` row so that
   * `PageContentDumper.dumpPagesWithMissingContent` fetches its wikitext.
   *
   * Opt-in (`DUMP_ALL_MAINSPACE=true`, see DevService): the category-driven
   * lists miss concept articles (e.g. "Scimitar", "Currencies", "Boss") that
   * corpus-wide tooling such as the first-link toolkit needs. The first run
   * fetches ~1,600 extra batched requests of content.
   *
   * Rows are upserted WITHOUT a page tag: tags drive the extractors and these
   * pages are deliberately not extractor input. They still get aliases from
   * the redirect sweep and edits through recentchanges / the dirty-row pass,
   * which cover every stored `wiki_page` row.
   */
  async dumpAllPagesPageList(): Promise<void> {
    this.logger.log("Dump all mainspace pages list");
    const pages = await this.fetchAllMainPagesList();
    this.logger.log(`Dump all mainspace pages list - ${pages.length} pages found`);
    await this.upsertWikiPages(pages.map((p) => ({ id: p.pageid, title: p.title, namespace: 0 })));
    this.logger.log("Dump all mainspace pages list - Completed");
  }

  async getWikiPageListDB(): Promise<Array<typeof WikiPage.$inferSelect>> {
    return this.db.select().from(WikiPage);
  }

  getWikiPageList(): WikiPageSlim[] {
    return this.getPageList(this.paths.WIKI_PAGE_LIST);
  }

  /**
   * Rebuilds the `aliases` (names of redirects pointing at the page) of every
   * wiki page in the DB.
   *
   * 1. For each namespace the DB tracks, fetch every redirect targeting it as
   *    `{from, to}` pairs (`WikiRequestService.queryRedirectPairs`, up to 500
   *    pairs per request; redirects from any namespace are included).
   * 2. Rebuild aliases from scratch via {@link rebuildAliases}: deleted or
   *    retargeted redirects are dropped, still-valid ones keep their order.
   * 3. Persist changed rows in batches of {@link REDIRECT_DB_BATCH_SIZE}.
   *
   * Guarded: if the sweep returns nothing, or far fewer aliases than are
   * stored today ({@link MIN_ALIAS_SHARE_FOR_REBUILD}), nothing is written.
   */
  async dumpRedirectList(): Promise<void> {
    this.logger.log("Start: Dumping redirect list");
    const allPages = await this.getWikiPageListDB();
    if (allPages.length === 0) {
      this.logger.log("End: Dumping redirect list (no pages)");
      return;
    }

    const namespaces = [...new Set(allPages.map((p) => p.namespace ?? 0))].sort((a, b) => a - b);
    const pairs: RedirectPair[] = [];
    for (const ns of namespaces) {
      const nsPairs = await this.wikiRequestService.queryRedirectPairs(ns);
      this.logger.log(`Redirects to namespace ${ns}: ${nsPairs.length}`);
      pairs.push(...nsPairs);
    }

    const storedAliases = allPages.reduce((n, p) => n + (p.aliases?.length ?? 0), 0);
    const knownIds = new Set(allPages.map((p) => p.id));
    const foundAliases = pairs.filter((p) => knownIds.has(p.toPageId)).length;
    if (foundAliases === 0 || foundAliases < storedAliases * MIN_ALIAS_SHARE_FOR_REBUILD) {
      this.logger.warn(
        `Redirect sweep found ${foundAliases} aliases for tracked pages but ${storedAliases} ` +
          "are stored; not rebuilding aliases",
      );
      return;
    }

    const toUpdate = rebuildAliases(allPages, pairs);
    this.logger.log(`${toUpdate.length} / ${allPages.length} pages have changed aliases`);

    const totalDbChunks = Math.ceil(toUpdate.length / REDIRECT_DB_BATCH_SIZE);
    for (let i = 0; i < toUpdate.length; i += REDIRECT_DB_BATCH_SIZE) {
      const chunk = toUpdate.slice(i, i + REDIRECT_DB_BATCH_SIZE);
      await this.db.batch(
        // @ts-expect-error - drizzle batch typing is overly strict across versions
        chunk.map(({ id, aliases }) =>
          this.db.update(WikiPage).set({ aliases }).where(eq(WikiPage.id, id)),
        ),
      );
      const chunkNo = Math.floor(i / REDIRECT_DB_BATCH_SIZE) + 1;
      this.logger.debug(
        `Persisted redirect chunk ${chunkNo} / ${totalDbChunks} (${chunk.length} rows)`,
      );
    }

    this.logger.log("End: Dumping redirect list");
  }

  /**
   * Fetches the list of all items
   * From the wiki itself, and returns a list of slim pages.
   */
  async fetchAllItemPageList(category = "Items"): Promise<WikiPageSlim[]> {
    this.logger.log("Dump all item page list");

    const properties = {
      action: "query",
      list: "categorymembers",
      cmtitle: `Category:${category}`,
      cmlimit: "max",
      format: "json",
    };

    const pages = await this.wikiRequestService.queryAllPagesPromise<WikiPageSlim>(
      "categorymembers",
      properties,
    );

    this.logger.log("Dump all item page list - Completed");

    // Wiki responses have 'ns' property, remove it
    return pages
      .map((p) => ({
        pageid: p.pageid,
        title: p.title,
        redirects: [],
      }))
      .filter((page) => !page.title.startsWith("Category:"));
  }

  /**
   * Fetches the list of all items that are listed on the GE
   */
  fetchGEItemPageList(): Promise<WikiPageSlim[]> {
    return this.fetchAllItemPageList("Grand Exchange items");
  }

  /**
   * Writes the all item list to the disk
   */
  async dumpAllItemPageList(): Promise<void> {
    const pages = await this.fetchAllItemPageList();

    await this.registerAndTagPages(pages, PageTags.ITEM);
    // await this.saveFile(ALL_ITEM_PAGE_LIST, pages);
  }

  getAllItems(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_ITEM_PAGE_LIST);
  }

  /**
   * Writes the GE page list to the disk
   */
  async dumpGEItemPageList(): Promise<void> {
    this.logger.log("Dump GE item page list");
    const pages = await this.fetchGEItemPageList();
    this.logger.log("Dump GE item page list - Done");

    await this.registerAndTagPages(pages, PageTags.GE_ITEM);
    await this.saveFile(this.paths.GE_ITEM_PAGE_LIST, pages);
  }

  getGEItems(): WikiPageSlim[] {
    return this.getPageList(this.paths.GE_ITEM_PAGE_LIST);
  }

  async fetchItemSetsPageList() {
    return this.fetchAllItemPageList("Item_sets");
  }
  async dumpItemSetsPageList() {
    this.logger.log("Dump item set page list");
    const pages = await this.fetchItemSetsPageList();
    this.logger.log("Dump item set page list - Completed");

    await this.registerAndTagPages(pages, PageTags.SET);
    // await this.saveFile(ALL_SETS_PAGE_LIST, pages);
  }

  getItemSets(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_SETS_PAGE_LIST);
  }

  async fetchShopPageList() {
    return this.fetchAllItemPageList("Shops");
  }
  async dumpShopPageList() {
    this.logger.log("Dump shop page list");
    const pages = await this.fetchShopPageList();
    this.logger.log("Dump shop page list - Completed");

    await this.registerAndTagPages(pages, PageTags.SHOP);
    // await this.saveFile(ALL_SHOPS_PAGE_LIST, pages);
  }

  getShops(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_SHOPS_PAGE_LIST);
  }

  async fetchMonstersPageList() {
    return this.fetchAllItemPageList(this.game.monstersCategory);
  }

  async dumpMonstersPageList() {
    this.logger.log("Dump monster page list");
    const pages = await this.fetchMonstersPageList();
    this.logger.log("Dump monster page list");

    await this.registerAndTagPages(pages, PageTags.MONSTER);
  }

  getMonsters(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_MONSTERS_PAGE_LIST);
  }

  async fetchPrayersPageList() {
    return this.fetchAllItemPageList("Prayers");
  }

  async dumpPrayersPageList() {
    this.logger.log("Dump prayer page list");
    const pages = await this.fetchPrayersPageList();
    this.logger.log("Dump prayer page list - Completed");

    await this.registerAndTagPages(pages, PageTags.PRAYER);
  }

  getPrayers(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_PRAYERS_PAGE_LIST);
  }

  async fetchSpellsPageList() {
    return this.fetchAllItemPageList("Spells");
  }

  async dumpSpellsPageList() {
    this.logger.log("Dump spell page list");
    const pages = await this.fetchSpellsPageList();
    this.logger.log("Dump spell page list - Completed");

    await this.registerAndTagPages(pages, PageTags.SPELL);
  }

  getSpells(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_SPELLS_PAGE_LIST);
  }

  /**
   * Fetches all pages transcluding {{Infobox Location}} — regions, cities,
   * settlements, dungeons, and other named places.
   */
  fetchLocationPageList(): Promise<WikiPageSlim[]> {
    return this.fetchTemplatePageList("Infobox Location");
  }

  async dumpLocationPageList() {
    this.logger.log("Dump location page list");
    const pages = await this.fetchLocationPageList();
    this.logger.log("Dump location page list - Completed");

    await this.registerAndTagPages(pages, PageTags.LOCATION);
    await this.saveFile(this.paths.ALL_LOCATIONS_PAGE_LIST, pages);
  }

  getLocations(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_LOCATIONS_PAGE_LIST);
  }

  async fetchInfoboxPageList(template: string) {
    return this.fetchTemplatePageList(template);
  }

  async dumpNpcPageList() {
    this.logger.log("Dump NPC page list");
    const pages = await this.fetchInfoboxPageList("Infobox NPC");
    await this.registerAndTagPages(pages, PageTags.NPC);
    this.logger.log("Dump NPC page list - Completed");
  }

  getNpcs(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_NPCS_PAGE_LIST);
  }

  async dumpSceneryPageList() {
    this.logger.log("Dump scenery page list");
    const pages = await this.fetchInfoboxPageList("Infobox Scenery");
    await this.registerAndTagPages(pages, PageTags.SCENERY);
    this.logger.log("Dump scenery page list - Completed");
  }

  getScenery(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_SCENERY_PAGE_LIST);
  }

  async dumpQuestPageList() {
    this.logger.log("Dump quest page list");
    const pages = await this.fetchInfoboxPageList("Infobox Quest");
    await this.registerAndTagPages(pages, PageTags.QUEST);
    this.logger.log("Dump quest page list - Completed");
  }

  getQuests(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_QUESTS_PAGE_LIST);
  }

  /**
   * Fetches every `/Quick guide` subpage. On the wiki these are tagged with
   * the `{{Quick Guide}}` template at the top of the page; we filter to titles
   * ending in `/Quick guide` to avoid stray transclusions of the template.
   */
  async fetchQuestGuidePageList(): Promise<WikiPageSlim[]> {
    const pages = await this.fetchTemplatePageList("Quick Guide");
    return pages.filter((p) => /\/Quick guide$/i.test(p.title));
  }

  async dumpQuestGuidePageList() {
    this.logger.log("Dump quest guide page list");
    const pages = await this.fetchQuestGuidePageList();
    this.logger.log(`Dump quest guide page list - ${pages.length} guides found`);

    await this.registerAndTagPages(pages, PageTags.QUEST_GUIDE);
    await this.saveFile(this.paths.ALL_QUEST_GUIDES_PAGE_LIST, pages);
    this.logger.log("Dump quest guide page list - Completed");
  }

  getQuestGuides(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_QUEST_GUIDES_PAGE_LIST);
  }

  async dumpActivityPageList() {
    this.logger.log("Dump activity page list");
    const pages = await this.fetchInfoboxPageList("Infobox Activity");
    await this.registerAndTagPages(pages, PageTags.ACTIVITY);
    this.logger.log("Dump activity page list - Completed");
  }

  getActivities(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_ACTIVITIES_PAGE_LIST);
  }

  async dumpMusicPageList() {
    this.logger.log("Dump music page list");
    const pages = await this.fetchInfoboxPageList("Infobox Music");
    await this.registerAndTagPages(pages, PageTags.MUSIC);
    await this.saveFile(this.paths.ALL_MUSIC_PAGE_LIST, pages);
    this.logger.log("Dump music page list - Completed");
  }

  getMusic(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_MUSIC_PAGE_LIST);
  }

  /**
   * Fetches every page in the `Update:` namespace (ns=112). These are the
   * historical Jagex newsposts (game updates, patch notes, developer blogs,
   * behind the scenes, etc.). Uses `allpages` scoped to ns=112 because the
   * main wiki dump (`fetchWikiPageList`) only covers the main namespace.
   */
  fetchNewsPageList(): Promise<WikiPageSlim[]> {
    const properties = {
      action: "query",
      list: "allpages",
      apnamespace: String(this.game.newsNamespace),
      aplimit: "max",
      format: "json",
      apfilterredir: "nonredirects",
    };

    return this.wikiRequestService
      .queryAllPagesPromise<WikiPageSlim>("allpages", properties)
      .then((pages) => pages.map((p) => ({ pageid: p.pageid, title: p.title, redirects: [] })));
  }

  async dumpNewsPageList() {
    this.logger.log("Dump news page list");
    const pages = await this.fetchNewsPageList();
    this.logger.log(`Dump news page list - ${pages.length} articles found`);

    // The Update namespace is not part of the main dump, so seed the WikiPage
    // rows here. Once they exist with null text, `dumpPagesWithMissingContent`
    // will fetch their bodies on the next pass.
    await this.registerAndTagPages(pages, PageTags.NEWS, this.game.newsNamespace);
    await this.saveFile(this.paths.ALL_NEWS_PAGE_LIST, pages);
    this.logger.log("Dump news page list - Completed");
  }

  getNews(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_NEWS_PAGE_LIST);
  }

  async fetchTemplatePageList(template: string): Promise<WikiPageSlim[]> {
    const properties = {
      action: "query",
      list: "embeddedin",
      eititle: `Template:${template}`,
      eilimit: "max",
      format: "json",
    };

    const pages = await this.wikiRequestService.queryAllPagesPromise<WikiPageSlim>(
      "embeddedin",
      properties,
    );

    // Wiki responses have 'ns' property, remove it
    return pages
      .map((p) => ({
        pageid: p.pageid,
        title: p.title,
        redirects: [],
      }))
      .filter((page) => !page.title.includes(":"));
  }

  fetchItemSpawnPageList(): Promise<WikiPageSlim[]> {
    return this.fetchTemplatePageList("ItemSpawnLine");
  }

  async dumpItemSpawnPageList() {
    this.logger.log("Dump item spawn page list");
    const pages = await this.fetchItemSpawnPageList();
    this.logger.log("Dump item spawn page list - Completed");

    await this.registerAndTagPages(pages, PageTags.ITEM_SPAWN);
    // await this.saveFile(ALL_ITEM_SPAWNS_PAGE_LIST, pages);
  }

  getItemSpawns(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_ITEM_SPAWNS_PAGE_LIST);
  }

  /**
   * Fetches all pages transcluding {{Recipe}}. This captures recipes that live
   * on skill pages and other non-item pages, expanding coverage beyond items.
   */
  fetchRecipePageList(): Promise<WikiPageSlim[]> {
    return this.fetchTemplatePageList(this.game.recipeTemplate);
  }

  async dumpRecipePageList() {
    this.logger.log("Dump recipe page list");
    const pages = await this.fetchRecipePageList();
    this.logger.log("Dump recipe page list - Completed");

    await this.registerAndTagPages(pages, PageTags.RECIPE);
    await this.saveFile(this.paths.ALL_RECIPES_PAGE_LIST, pages);
  }

  getRecipes(): WikiPageSlim[] {
    return this.getPageList(this.paths.ALL_RECIPES_PAGE_LIST);
  }

  /**
   * Identifies skill-resource pages (trees, rocks, fishing spots, ...) by
   * scanning the wikitext already stored in the local DB for
   * `{{<Skill> info}}` template transclusions — no wiki API call.
   *
   * Unlike the other dump methods this runs entirely offline, so it MUST be
   * called after `dumpPagesWithMissingContent()` has filled the page text.
   * Pages are read in keyset batches keyed on `id` to keep memory flat.
   */
  async dumpSkillResourcePageList(): Promise<void> {
    this.logger.log("Scan DB for skill resource pages");

    const BATCH_SIZE = 2000;
    const pageIds: number[] = [];
    let cursor = 0;
    for (;;) {
      const rows = await this.db
        .select({ id: WikiPage.id, text: WikiPage.text })
        .from(WikiPage)
        .where(and(gt(WikiPage.id, cursor), isNotNull(WikiPage.text)))
        .orderBy(WikiPage.id)
        .limit(BATCH_SIZE);
      if (rows.length === 0) break;
      cursor = rows[rows.length - 1].id;

      for (const row of rows) {
        if (row.text && SKILL_INFO_TEMPLATE_PATTERN.test(row.text)) {
          pageIds.push(row.id);
        }
      }

      if (rows.length < BATCH_SIZE) break;
    }

    this.logger.log(`Scan DB for skill resource pages - ${pageIds.length} pages tagged`);
    await this.replaceTag(pageIds, PageTags.SKILL_RESOURCE);
    this.logger.log("Scan DB for skill resource pages - Completed");
  }

  async getPagesFromTag(tag: string): Promise<Array<typeof WikiPage.$inferSelect>> {
    const tags = await this.db.select().from(PageTag).where(eq(PageTag.tag, tag));
    const pageIds = tags.map((t) => t.wikiPageId);

    // Chunk the IN clause to stay under SQLite's 999-variable limit.
    const result: Array<typeof WikiPage.$inferSelect> = [];
    const CHUNK = 500;
    for (let i = 0; i < pageIds.length; i += CHUNK) {
      const chunk = pageIds.slice(i, i + CHUNK);
      const rows = await this.db.select().from(WikiPage).where(inArray(WikiPage.id, chunk));
      result.push(...rows);
    }
    return result;
  }

  private async saveFile(path: string, content: unknown): Promise<void> {
    await safeWriteFileSync(path, JSON.stringify(content, null, 2));
  }

  /**
   * Inserts slim WikiPage rows (id + title + namespace) so the content dumper
   * (`dumpPagesWithMissingContent`) finds them and fills in the remaining
   * fields (text, revisionId, ...). Without these rows, tagged pages have no
   * `wiki_page` entry, the content dumper fetches nothing, and every
   * extractor sees zero pages — which is how a run against a fresh local DB
   * produced an empty all-items.json.
   *
   * DB errors propagate: a swallowed failure would leave pages unregistered.
   */
  private async upsertWikiPages(
    pages: { id: number; title: string; namespace: number }[],
  ): Promise<void> {
    if (pages.length === 0) return;
    // Chunk to stay under SQLite's bound-variable limit (each upsert uses 3
    // vars).
    const BATCH = 250;
    for (let i = 0; i < pages.length; i += BATCH) {
      const chunk = pages.slice(i, i + BATCH);
      await this.db.batch(
        // @ts-ignore - drizzle batch typing is overly strict across versions
        chunk.map((page) =>
          this.db
            .insert(WikiPage)
            .values({
              id: page.id,
              title: page.title,
              namespace: page.namespace,
            })
            .onConflictDoUpdate({
              target: WikiPage.id,
              set: { title: page.title, namespace: page.namespace },
            }),
        ),
      );
    }
  }

  /**
   * Upserts slim `wiki_page` rows for every page in the list and makes the
   * list the complete set of pages carrying `tag` (see {@link replaceTag}).
   * The rows are what `dumpPagesWithMissingContent` iterates; tagging alone
   * leaves page IDs with no row to fetch content for.
   */
  private async registerAndTagPages(
    pages: WikiPageSlim[],
    tag: string,
    namespace: number = 0,
  ): Promise<void> {
    if (pages.length === 0) {
      this.logger.warn(`Page list for tag "${tag}" is empty; keeping the existing tags`);
      return;
    }
    await this.upsertWikiPages(pages.map((p) => ({ id: p.pageid, title: p.title, namespace })));
    await this.replaceTag(
      pages.map((p) => p.pageid),
      tag,
    );
  }

  /**
   * Tags `pageIds` with `tag` and removes the tag from pages no longer in the
   * list (deleted, moved out of the category, template removed...).
   *
   * Pruning is guarded: it only happens when the new list is non-empty and
   * has at least {@link MIN_LIST_SHARE_FOR_TAG_PRUNE} of the currently tagged
   * pages; otherwise a warning is logged and the old tags stay. Pruned pages
   * are marked dirty (`full_revision_id = NULL`) so the next content pass
   * re-fetches them, which deletes the row if the page itself was deleted.
   */
  private async replaceTag(pageIds: number[], tag: string): Promise<void> {
    await this.addTag(pageIds, tag);

    const tagged = await this.db
      .select({ id: PageTag.wikiPageId })
      .from(PageTag)
      .where(eq(PageTag.tag, tag));
    const current = new Set(pageIds);
    const stale = tagged.map((r) => r.id).filter((id) => !current.has(id));
    if (stale.length === 0) return;

    if (current.size === 0 || current.size < tagged.length * MIN_LIST_SHARE_FOR_TAG_PRUNE) {
      this.logger.warn(
        `Tag "${tag}": new list has ${current.size} pages but ${tagged.length} are tagged; ` +
          `not pruning ${stale.length} stale tag(s)`,
      );
      return;
    }

    this.logger.log(
      `Tag "${tag}": removing ${stale.length} stale tag(s): ${stale.slice(0, 20).join(", ")}`,
    );
    for (let i = 0; i < stale.length; i += ID_CHUNK) {
      const chunk = stale.slice(i, i + ID_CHUNK);
      await this.db
        .delete(PageTag)
        .where(and(eq(PageTag.tag, tag), inArray(PageTag.wikiPageId, chunk)));
      await this.db
        .update(WikiPage)
        .set({ fullfetchRevisionId: null })
        .where(and(inArray(WikiPage.id, chunk), isNotNull(WikiPage.text)));
    }
  }

  /** DB errors propagate (one failed batch used to silently drop 500 tags). */
  private async addTag(pagesId: number[], tag: string) {
    if (pagesId.length === 0) return;
    // Each tag insert binds 2 vars; chunk at 500 to stay under SQLite's
    // 999-variable default limit.
    for (let i = 0; i < pagesId.length; i += ID_CHUNK) {
      const chunk = pagesId.slice(i, i + ID_CHUNK);
      await this.db.batch(
        // @ts-ignore
        chunk.map((pageId) =>
          this.db.insert(PageTag).values({ wikiPageId: pageId, tag }).onConflictDoNothing(),
        ),
      );
    }
  }

  private getPageList(path: string): WikiPageSlim[] {
    if (!existsSync(path)) {
      return [];
    }
    return JSON.parse(readFileSync(path, "utf-8"));
  }
}
