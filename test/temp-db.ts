import { DatabaseService } from "../src/modules/database/database.service";
import { PageTag, WikiPage } from "../src/modules/database/schema";

/** A {@link DatabaseService} backed by an in-memory SQLite database. */
export class TempDatabaseService extends DatabaseService {
  protected resolveLibSqlUrl(): string | undefined {
    return ":memory:";
  }
}

/**
 * A real in-memory SQLite database with the production schema, for dumper
 * tests that need actual SQL semantics (deletes, NULL comparisons...).
 */
export async function createTempDb() {
  const service = new TempDatabaseService();
  await service.onModuleInit();
  const db = service.getDb();

  return {
    service,
    db,
    async insertPages(rows: Array<typeof WikiPage.$inferInsert>) {
      if (rows.length > 0) await db.insert(WikiPage).values(rows);
    },
    async tag(ids: number[], tag: string) {
      if (ids.length > 0)
        await db.insert(PageTag).values(ids.map((id) => ({ wikiPageId: id, tag })));
    },
    async pages() {
      return db.select().from(WikiPage).orderBy(WikiPage.id);
    },
    async taggedIds(tag: string) {
      const rows = await db.select().from(PageTag);
      return rows
        .filter((r) => r.tag === tag)
        .map((r) => r.wikiPageId)
        .sort((a, b) => a - b);
    },
    cleanup() {
      db.$client.close();
    },
  };
}

export type TempDb = Awaited<ReturnType<typeof createTempDb>>;
