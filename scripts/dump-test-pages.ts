/**
 * Writes test fixtures (test/pages/<pageId>.json) from the local scraper DB.
 * No wiki requests: the pages must already be in the DB (run a dump first).
 *
 * Usage: npm run fixtures:dump [-- <pageId1> <pageId2> ...]
 *        (or: npx tsx scripts/dump-test-pages.ts ...)
 * No args = dumps every page referenced in the TestPages constant.
 * Reads DB_PATH (default data/database.sqlite). Exits non-zero when the DB
 * can't be read or any requested page id is missing from it.
 */

import "dotenv/config";
import { createClient } from "@libsql/client";
import { drizzle } from "drizzle-orm/libsql";
import * as schema from "../src/modules/database/schema";
import { inArray } from "drizzle-orm";
import * as fs from "fs";
import path from "path";
import { pathToFileURL } from "url";
import { TestPages } from "../src/constants/test-pages";

const DB_PATH = path.resolve(process.env.DB_PATH || "data/database.sqlite");
const OUTPUT_DIR = path.resolve(__dirname, "../test/pages");

interface PageFixture {
  id: number;
  title: string;
  text: string | null;
  html: string | null;
  aliases: string[] | null;
}

async function main(): Promise<number> {
  if (!fs.existsSync(DB_PATH)) {
    console.error(`DB not found: ${DB_PATH} (set DB_PATH)`);
    return 1;
  }
  const client = createClient({ url: pathToFileURL(DB_PATH).href });
  try {
    const db = drizzle(client, { schema });

    const args = process.argv.slice(2);
    const invalid = args.filter((a) => !/^\d+$/.test(a));
    if (invalid.length > 0) {
      console.error(`Not page ids: ${invalid.join(", ")}`);
      return 1;
    }
    const pageIds = args.length > 0 ? args.map(Number) : Object.values(TestPages);

    const pages = await db
      .select({
        id: schema.WikiPage.id,
        title: schema.WikiPage.title,
        text: schema.WikiPage.text,
        html: schema.WikiPage.html,
        aliases: schema.WikiPage.aliases,
      })
      .from(schema.WikiPage)
      .where(inArray(schema.WikiPage.id, pageIds));

    fs.mkdirSync(OUTPUT_DIR, { recursive: true });
    for (const page of pages) {
      const fixture: PageFixture = {
        id: page.id,
        title: page.title,
        text: page.text,
        html: page.html,
        aliases: page.aliases,
      };

      const outPath = path.join(OUTPUT_DIR, `${page.id}.json`);
      fs.writeFileSync(outPath, JSON.stringify(fixture, null, 2));
      console.log(`Wrote ${outPath} (${page.title})`);
    }

    console.log(`\nDone: ${pages.length} pages dumped to ${OUTPUT_DIR}`);

    const found = new Set(pages.map((p) => p.id));
    const missing = [...new Set(pageIds)].filter((id) => !found.has(id));
    if (missing.length > 0) {
      console.error(`Not in ${DB_PATH}: ${missing.join(", ")}`);
      return 1;
    }
    return 0;
  } finally {
    client.close();
  }
}

main().then(
  (code) => process.exit(code),
  (err) => {
    console.error("Failed to dump test pages:", err);
    process.exit(1);
  },
);
