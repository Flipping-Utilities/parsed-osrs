import { Injectable } from "@nestjs/common";
import * as rs3Paths from "../../constants/rs3-paths";
import {
  PageListDumper,
  PageListGameConfig,
  PageListPaths,
} from "../../modules/dumpers/page-list.dumper";
import { Rs3DatabaseService } from "../database/rs3-database.service";
import { Rs3WikiRequestService } from "../wiki/rs3-wiki-request.service";

export const RS3_PAGE_LIST_CONFIG: PageListGameConfig = {
  // RS3 uses `Category:Bestiary` (`Category:Monsters` has 0 pages).
  monstersCategory: "Bestiary",
  // RS3 wiki uses ns=100 for the `Update:` namespace — NOT ns=112 (which is
  // Exchange:). Verified via `action=query&meta=siteinfo&siprop=namespaces`.
  newsNamespace: 100,
  // `{{Infobox Recipe}}` is the RS3 counterpart of OSRS's `{{Recipe}}`. It
  // lives directly on item pages, so the page list mirrors the item-page list
  // plus any non-item pages that document a recipe.
  recipeTemplate: "Infobox Recipe",
};

/**
 * RS3 counterpart of {@link PageListDumper}: same category walks, tagging and
 * redirect sweep, against the RS3 wiki, the RS3 SQLite DB and the
 * `data/rs3/...` page-list files, with {@link RS3_PAGE_LIST_CONFIG}.
 *
 * Extractor-level RS3 markup differences (different infoboxes, absent
 * `{{LocLine}}`, etc.) are handled by the extractors, not here.
 */
@Injectable()
export class Rs3PageListDumper extends PageListDumper {
  constructor(wikiRequestService: Rs3WikiRequestService, databaseService: Rs3DatabaseService) {
    super(wikiRequestService, databaseService);
  }

  protected get paths(): PageListPaths {
    return rs3Paths;
  }

  protected get game(): PageListGameConfig {
    return RS3_PAGE_LIST_CONFIG;
  }
}
