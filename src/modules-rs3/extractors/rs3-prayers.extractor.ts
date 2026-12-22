import { Injectable, Logger } from "@nestjs/common";
import { existsSync, readFileSync } from "fs";
import { safeWriteFileSync } from "../../utils/safe-write";
import { ExtractReport } from "../../utils/extract-report";
import { ALL_PRAYERS } from "../../constants/rs3-paths";
import { Prayer } from "../../types";
import { PageTags } from "../../constants/tags";
import { parsePrayerFromContent } from "../../modules/extractors/prayers.extractor";
import { Rs3PageContentDumper } from "../dumpers/rs3-page-content.dumper";
import { Rs3PageListDumper } from "../dumpers/rs3-page-list.dumper";

/** RS3 counterpart of {@link PrayersExtractor}. */
@Injectable()
export class Rs3PrayersExtractor {
  private logger = new Logger(Rs3PrayersExtractor.name);
  private cachedPrayers: Prayer[] | null = null;

  constructor(
    private readonly pageListDumper: Rs3PageListDumper,
    private readonly pageContentDumper: Rs3PageContentDumper,
  ) {}

  public async extractAllPrayers(): Promise<Prayer[]> {
    this.logger.log("Start: Extracting prayers (RS3)");

    const prayerPages = await this.pageListDumper.getPagesFromTag(PageTags.PRAYER);
    const length = prayerPages.length;
    const prayers: Prayer[] = [];
    let i = 0;
    const report = new ExtractReport("rs3-prayers", this.logger);
    for await (const page of prayerPages) {
      if (i++ % 100 === 0) {
        this.logger.debug(`Prayers: ${i}/${length}`);
      }
      const prayer = await report.forPage(page, () => this.extractPrayerFromPageId(page.id));
      if (prayer) {
        prayers.push(prayer);
      }
    }

    prayers.sort((a, b) => a.name.localeCompare(b.name));
    if (prayers.length) {
      await safeWriteFileSync(ALL_PRAYERS, JSON.stringify(prayers, null, 2));
    }

    report.write();
    this.logger.log("Done: Extracting prayers (RS3)");
    return prayers;
  }

  public getAllPrayers(): Prayer[] | null {
    if (!this.cachedPrayers) {
      if (!existsSync(ALL_PRAYERS)) {
        return null;
      }
      try {
        this.cachedPrayers = JSON.parse(readFileSync(ALL_PRAYERS, "utf8"));
      } catch (e) {
        this.logger.warn("all prayers has invalid content", e);
      }
    }
    return this.cachedPrayers;
  }

  private async extractPrayerFromPageId(pageId: number): Promise<Prayer | null> {
    const page = await this.pageContentDumper.getDBPageFromId(pageId);
    if (!page || !page.text) {
      return null;
    }
    return parsePrayerFromContent(page.text, page.title, page.aliases || []);
  }
}
