import { Injectable, Logger, type OnModuleInit } from "@nestjs/common";
import { runIncrementalDump, shouldSkipDump } from "../dumpers/dump-cursor";
import { ModuleDumper } from "../dumpers/module.dumper";
import { PageContentDumper } from "../dumpers/page-content.dumper";
import { PageListDumper } from "../dumpers/page-list.dumper";
import { DatabaseService } from "../database/database.service";
import { ActivitiesExtractor } from "../extractors/activities.extractor";
import { ItemsExtractor } from "../extractors/items.extractor";
import { LocationsExtractor } from "../extractors/locations.extractor";
import { MonstersExtractor } from "../extractors/monsters.extractor";
import { MusicExtractor } from "../extractors/music.extractor";
import { NpcsExtractor } from "../extractors/npcs.extractor";
import { NewsExtractor } from "../extractors/news.extractor";
import { PrayersExtractor } from "../extractors/prayers.extractor";
import { QuestsExtractor } from "../extractors/quests.extractor";
import { RecipesExtractor } from "../extractors/recipes.extractor";
import { SceneryExtractor } from "../extractors/scenery.extractor";
import { SetsExtractor } from "../extractors/sets.extractor";
import { ShopsExtractor } from "../extractors/shops.extractor";
import { SkillResourcesExtractor } from "../extractors/skill-resources.extractor";
import { SpellsExtractor } from "../extractors/spells.extractor";
import { SpawnExtractor } from "../extractors/spawn.extractor";
import { TemplateExtractor } from "../extractors/template.extractor";
import { runSteps } from "../../utils/pipeline-status";

@Injectable()
export class DevService implements OnModuleInit {
  private logger = new Logger(DevService.name);
  constructor(
    private readonly pageListDumper: PageListDumper,
    private readonly pageContentDumper: PageContentDumper,
    private readonly moduleDumper: ModuleDumper,
    private readonly databaseService: DatabaseService,
    private readonly itemsExtractor: ItemsExtractor,
    private readonly setsExtractor: SetsExtractor,
    private readonly recipesExtractor: RecipesExtractor,
    private readonly shopsExtractor: ShopsExtractor,
    private readonly skillResourcesExtractor: SkillResourcesExtractor,
    private readonly monstersExtractor: MonstersExtractor,
    private readonly spawnExtractor: SpawnExtractor,
    private readonly templateExtractor: TemplateExtractor,
    private readonly prayersExtractor: PrayersExtractor,
    private readonly spellsExtractor: SpellsExtractor,
    private readonly locationsExtractor: LocationsExtractor,
    private readonly npcsExtractor: NpcsExtractor,
    private readonly newsExtractor: NewsExtractor,
    private readonly sceneryExtractor: SceneryExtractor,
    private readonly questsExtractor: QuestsExtractor,
    private readonly activitiesExtractor: ActivitiesExtractor,
    private readonly musicExtractor: MusicExtractor,
  ) {}

  /**
   * NestJS guarantees this fires AFTER all of this service's dependencies
   * have finished their own `onModuleInit` — including
   * {@link DatabaseService.onModuleInit}, which creates the schema. Doing the
   * work here (rather than in the constructor) is what guarantees the `kv`
   * table exists by the time `shouldSkipDump` queries it.
   */
  async onModuleInit(): Promise<void> {
    await this.testTheThing();
  }

  async testTheThing() {
    await this.dumpEverything();
    // await this.pageListDumper.dumpQuestPageList();
    // await this.pageListDumper.dumpQuestGuidePageList();
    // await this.questsExtractor.extractAllQuests();
  }

  async dumpEverything() {
    if (await shouldSkipDump(this.databaseService, process.env.MIN_REFRESH_HOURS)) {
      this.logger.log(
        "Skipping wiki dump — last run is more recent than MIN_REFRESH_HOURS. " +
          "Re-extracting only.",
      );
    } else {
      // The skip gate is stamped when the dump starts (a crashing dump is not
      // retried every cron tick); the recentchanges cursor only advances once
      // the dump completed. See dump-cursor.ts.
      await runIncrementalDump(this.databaseService, (since) => this.dumpWikiContent(since));
    }
    await this.extractWikiContent();
  }

  /**
   * @param previousDumpAt start of the last completed dump; pages edited on
   *   the wiki since then are re-fetched. `null` re-fetches every page.
   */
  async dumpWikiContent(previousDumpAt: Date | null = null) {
    await this.pageListDumper.dumpAllItemPageList();
    await this.pageListDumper.dumpGEItemPageList();
    await this.pageListDumper.dumpItemSetsPageList();
    await this.pageListDumper.dumpMonstersPageList();
    await this.pageListDumper.dumpShopPageList();
    await this.pageListDumper.dumpPrayersPageList();
    await this.pageListDumper.dumpSpellsPageList();
    await this.pageListDumper.dumpRecipePageList();
    await this.pageListDumper.dumpLocationPageList();
    await this.pageListDumper.dumpNpcPageList();
    await this.pageListDumper.dumpSceneryPageList();
    await this.pageListDumper.dumpQuestPageList();
    await this.pageListDumper.dumpQuestGuidePageList();
    await this.pageListDumper.dumpActivityPageList();
    await this.pageListDumper.dumpItemSpawnPageList();
    await this.pageListDumper.dumpNewsPageList();
    await this.pageListDumper.dumpMusicPageList();
    // Opt-in: every mainspace article, for corpus-wide tooling (first-link toolkit).
    if (process.env.DUMP_ALL_MAINSPACE === "true") {
      await this.pageListDumper.dumpAllPagesPageList();
    }
    await this.moduleDumper.dumpAllModules();
    await this.pageContentDumper.dumpPagesWithMissingContent();
    await this.pageContentDumper.refreshChangedPages(previousDumpAt);
    // Rows left dirty by a failed fetch, a crashed run or a pruned tag.
    await this.pageContentDumper.dumpDirtyPages();
    // Skill-resource identification scans the dumped wikitext in the DB, so
    // it must run after the content dumper has filled the page text.
    await this.pageListDumper.dumpSkillResourcePageList();
    // Aliases change slowly — the sweep is ~1 request per 500 redirects
    // (a few minutes per game). Gate on SKIP_REDIRECT_REFRESH so daily cron
    // can opt out and only the weekly run pays the cost.
    if (process.env.SKIP_REDIRECT_REFRESH !== "true") {
      await this.pageListDumper.dumpRedirectList();
    } else {
      this.logger.log("Skipping redirect refresh (SKIP_REDIRECT_REFRESH=true)");
    }
  }

  async extractWikiContent() {
    // Each extractor is isolated: a failure in one (e.g. a transient
    // Windows file lock on its output) logs an error but lets the rest
    // of the pipeline finish instead of crashing the whole run. Failures are
    // recorded so main.ts exits non-zero and the cron does not publish them.
    const steps: Array<[string, () => Promise<unknown>]> = [
      ["items", () => this.itemsExtractor.extractAllItems()],
      ["sets", () => this.setsExtractor.extractAllSets()],
      ["recipes", () => this.recipesExtractor.extractAllRecipes()],
      ["shops", () => this.shopsExtractor.extractAllShops()],
      ["skill resources", () => this.skillResourcesExtractor.extractAllSkillResources()],
      ["monsters", () => this.monstersExtractor.extractAllMonsters()],
      ["spawns", () => this.spawnExtractor.extractAllItemSpawns()],
      ["prayers", () => this.prayersExtractor.extractAllPrayers()],
      ["spells", () => this.spellsExtractor.extractAllSpells()],
      ["locations", () => this.locationsExtractor.extractAllLocations()],
      ["npcs", () => this.npcsExtractor.extractAllNpcs()],
      ["scenery", () => this.sceneryExtractor.extractAllScenery()],
      ["quests", () => this.questsExtractor.extractAllQuests()],
      ["activities", () => this.activitiesExtractor.extractAllActivities()],
      ["news", () => this.newsExtractor.extractAllNews()],
      ["music", () => this.musicExtractor.extractAllMusic()],
      ["templates", () => this.templateExtractor.extractAllTemplates()],
    ];
    await runSteps(steps, (name, e) =>
      this.logger.error(`Extractor failed: ${name} — continuing with the rest`, e),
    );
  }
}
