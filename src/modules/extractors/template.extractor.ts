import { Injectable, Logger } from "@nestjs/common";
import { createHash } from "crypto";
import { existsSync, mkdirSync } from "fs";
import wtf from "wtf_wikipedia";

import path from "path";
import { TEMPLATE_FOLDER } from "../../constants/paths";
import { safeWriteFileSync } from "../../utils/safe-write";
import { PageListDumper } from "../dumpers";

interface Template {
  template: string;
  [property: string]: unknown;
}

/**
 * Output file stem per template name. Names are sanitised to `[a-z0-9_]`, so
 * different spellings ("Infobox item", "Infobox_Item", "infobox-item") used to
 * land on the same file and overwrite each other in page order. Now the name
 * with the most uses keeps the plain stem (ties: lexical order) and every other
 * colliding name gets a `__<hash>` suffix derived from the name itself, so the
 * mapping is deterministic and non-colliding names keep their existing files.
 */
export function templateFileNames(record: Record<string, unknown[]>): Map<string, string> {
  const groups = new Map<string, string[]>();
  for (const name of Object.keys(record)) {
    const stem = name.replace(/[^a-z0-9]/gi, "_").toLowerCase();
    const group = groups.get(stem);
    if (group) group.push(name);
    else groups.set(stem, [name]);
  }
  const out = new Map<string, string>();
  for (const [stem, names] of groups) {
    names.sort((a, b) => record[b].length - record[a].length || (a < b ? -1 : a > b ? 1 : 0));
    names.forEach((name, i) => {
      const hash = createHash("sha1").update(name).digest("hex").slice(0, 8);
      out.set(name, i === 0 ? stem : `${stem}__${hash}`);
    });
  }
  return out;
}

@Injectable()
export class TemplateExtractor {
  private logger: Logger = new Logger(TemplateExtractor.name);
  constructor(private readonly pageListDumper: PageListDumper) {}

  public async extractAllTemplates() {
    this.logger.log("Start: extracting templates");
    const allPageList = await this.pageListDumper.getWikiPageListDB();
    const templateRecord: Record<string, Array<any>> = {};

    const l = allPageList.length;
    for (let i = 0; i < l; i++) {
      if (i % 5000 === 4999) {
        this.logger.verbose(`${i + 1}/${l}`);
      }
      const page = allPageList[i];
      const meta = wtf(page.text!);
      const pageTemplates = meta.templates().map((v) => v.json()) as Array<Template>;
      pageTemplates
        .filter((t) => Object.keys(t).length > 1)
        .forEach((template) => {
          const templateName = template.template;
          if (!templateRecord[templateName]) {
            templateRecord[templateName] = [];
          }
          templateRecord[templateName].push(template);
        });
    }

    const fileNames = templateFileNames(templateRecord);
    for (const template of Object.keys(templateRecord)) {
      const location = TEMPLATE_FOLDER + `/${fileNames.get(template)}.json`;
      try {
        const dir = path.dirname(location);
        if (!existsSync(dir)) {
          mkdirSync(dir, { recursive: true });
        }

        await safeWriteFileSync(path.resolve(location), JSON.stringify(templateRecord[template]));
      } catch (e) {
        this.logger.error(e, template, location);
      }
    }
    this.logger.log("End: extracting templates");
  }
}
