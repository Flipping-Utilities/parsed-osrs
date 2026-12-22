import { Injectable } from "@nestjs/common";
import { WIKI_PAGES_FOLDER } from "../../constants/rs3-paths";
import { PageContentDumper } from "../../modules/dumpers/page-content.dumper";
import { Rs3DatabaseService } from "../database/rs3-database.service";
import { Rs3WikiRequestService } from "../wiki/rs3-wiki-request.service";

/**
 * RS3 counterpart of {@link PageContentDumper}: the same fetch/persist logic,
 * pointed at the RS3 wiki, the RS3 SQLite database and the RS3 output paths.
 */
@Injectable()
export class Rs3PageContentDumper extends PageContentDumper {
  constructor(wikiRequestService: Rs3WikiRequestService, databaseService: Rs3DatabaseService) {
    super(wikiRequestService, databaseService);
  }

  protected get outputDir(): string {
    return "./output-rs3";
  }

  protected get wikiPagesFolder(): string {
    return WIKI_PAGES_FOLDER;
  }
}
