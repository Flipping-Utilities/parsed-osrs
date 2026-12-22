import { Injectable } from "@nestjs/common";
import { MODULES_FOLDER } from "../../constants/rs3-paths";
import { ModuleDumper } from "../../modules/dumpers/module.dumper";
import { Rs3WikiRequestService } from "../wiki/rs3-wiki-request.service";

/**
 * RS3 counterpart of {@link ModuleDumper}: the same listing, revid gating,
 * exclusions and pruning, against the RS3 wiki, writing under
 * `data/rs3/modules/`.
 */
@Injectable()
export class Rs3ModuleDumper extends ModuleDumper {
  constructor(wikiRequestService: Rs3WikiRequestService) {
    super(wikiRequestService);
  }

  protected get modulesFolder(): string {
    return MODULES_FOLDER;
  }
}
