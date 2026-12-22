/**
 * Builds a relational SQLite snapshot of the extracted OSRS JSON (items,
 * equipment stats, sets, spawns, shops, recipes, monsters and drops).
 *
 * Usage: npm run build:db [-- --data <dir>] [-- --out <file>]
 *   --data  folder holding items/ and monsters/ (default: data)
 *   --out   output file (default: dist/wiki.sqlite)
 *
 * The schema comes from src/modules/database/output-schema.ts (the DDL is
 * generated from it with drizzle-kit). The database is built in memory in one
 * transaction, then written to the output file with VACUUM INTO.
 * Rows whose primary key was already inserted (duplicate item / monster ids
 * on the wiki) and null recipe materials are skipped and counted.
 *
 * Refuses to overwrite a scraper page store (a file with a `wiki_page`
 * table), so it can never wipe data/database.sqlite.
 */
import { createClient, type Client } from "@libsql/client";
import { drizzle } from "drizzle-orm/libsql";
import type { SQLiteTable } from "drizzle-orm/sqlite-core";
import * as fs from "fs";
import * as path from "path";

import * as outputSchema from "../src/modules/database/output-schema";
import type { Item, ItemSpawn } from "../src/types/item";
import type { Monster } from "../src/types/monster";
import type { Recipe, RecipeMaterial } from "../src/types/recipe";
import type { Set as ItemSetData } from "../src/types/sets";
import type { Shop } from "../src/types/shops";

const {
  item,
  equipmentStats,
  monster,
  monsterDrop,
  monsterDropTable,
  shop,
  shopItem,
  recipe,
  recipeSkill,
  recipeMaterial,
  itemSet,
  setComponent,
  itemSpawn,
} = outputSchema;

const ROOT = path.resolve(__dirname, "..");
export const DEFAULT_DATA_DIR = path.join(ROOT, "data");
export const DEFAULT_OUT_PATH = path.join(ROOT, "dist", "wiki.sqlite");
// Rows per INSERT; the widest table (monster) has ~50 columns, which keeps a
// statement far below SQLite's 32766 bound-parameter limit.
const BATCH_SIZE = 200;

export interface BuildOptions {
  dataDir?: string;
  outPath?: string;
  log?: (msg: string) => void;
}

export interface BuildResult {
  outPath: string;
  /** Rows per table, counted in the finished database. */
  tables: Record<string, number>;
  /** Source records that were not inserted, by reason. */
  skipped: Record<string, number>;
}

function readJsonFile<T>(filePath: string, log: (msg: string) => void): T[] | null {
  if (!fs.existsSync(filePath)) {
    log(`  Skipping ${path.relative(ROOT, filePath)} (not found)`);
    return null;
  }
  return JSON.parse(fs.readFileSync(filePath, "utf-8")) as T[];
}

/** Keeps the first record for each id; returns the kept records and the number dropped. */
export function dedupeById<T extends { id: number }>(rows: T[]): { kept: T[]; duplicates: number } {
  const seen = new Set<number>();
  const kept: T[] = [];
  for (const row of rows) {
    if (seen.has(row.id)) continue;
    seen.add(row.id);
    kept.push(row);
  }
  return { kept, duplicates: rows.length - kept.length };
}

// Files are only ever touched through ATTACH / VACUUM INTO on an in-memory
// connection: a libsql file connection keeps its handle open after close()
// until garbage collection, which blocks deleting the file on Windows.
async function hasTable(filePath: string, table: string): Promise<boolean> {
  const client = createClient({ url: ":memory:" });
  try {
    await client.execute({ sql: "ATTACH DATABASE ? AS target", args: [filePath] });
    try {
      const res = await client.execute({
        sql: "SELECT 1 FROM target.sqlite_master WHERE type = 'table' AND name = ?",
        args: [table],
      });
      return res.rows.length > 0;
    } finally {
      await client.execute("DETACH DATABASE target");
    }
  } finally {
    client.close();
  }
}

/** Throws unless `filePath` is absent or a database this script may replace. */
export async function assertReplaceable(filePath: string): Promise<void> {
  if (!fs.existsSync(filePath)) return;
  let isPageStore: boolean;
  try {
    isPageStore = await hasTable(filePath, "wiki_page");
  } catch (err) {
    throw new Error(`Refusing to overwrite ${filePath}: not a readable SQLite file (${err})`, {
      cause: err,
    });
  }
  if (isPageStore) {
    throw new Error(
      `Refusing to overwrite ${filePath}: it has a wiki_page table (scraper page store). Pick another --out.`,
    );
  }
}

function removeDbFiles(filePath: string) {
  for (const suffix of ["", "-journal", "-wal", "-shm"]) {
    fs.rmSync(filePath + suffix, { force: true });
  }
}

/** CREATE TABLE statements generated from output-schema.ts. */
async function outputSchemaDdl(): Promise<string[]> {
  const { generateSQLiteDrizzleJson, generateSQLiteMigration } = await import("drizzle-kit/api");
  const empty = await generateSQLiteDrizzleJson({});
  const current = await generateSQLiteDrizzleJson(outputSchema as Record<string, unknown>);
  return generateSQLiteMigration(empty, current);
}

type Insertable<T extends SQLiteTable> = T["$inferInsert"];

function toItemRow(it: Item): Insertable<typeof item> {
  return {
    id: it.id,
    historical: it.historical ?? false,
    name: it.name ?? "",
    examine: it.examine ?? "",
    image: it.image ?? null,
    aliases: it.aliases ?? [],
    isTradeable: it.isTradeable,
    isOnGrandExchange: it.isOnGrandExchange,
    isOnDmmGrandExchange: it.isOnDmmGrandExchange ?? false,
    isMembers: it.isMembers,
    isStackable: it.isStackable,
    isEquipable: it.isEquipable,
    isAlchable: it.isAlchable,
    isEdible: it.isEdible,
    isBankable: it.isBankable,
    isNoteable: it.isNoteable,
    stacksInBank: it.stacksInBank,
    isPlaceholder: it.isPlaceholder,
    isInMainGame: it.isInMainGame,
    value: it.value,
    weight: it.weight ?? null,
    limit: it.limit,
    quest: it.quest ?? "",
    drop: it.drop ?? "",
    geName: it.geName ?? "",
    respawnTime: it.respawnTime,
    options: it.options ?? [],
    wornOptions: it.wornOptions ?? [],
    relatedItems: it.relatedItems ?? [],
  };
}

function toMonsterRow(m: Monster): Insertable<typeof monster> {
  return {
    id: m.id,
    name: m.name ?? "",
    examine: m.examine ?? "",
    aliases: m.aliases ?? [],
    combatLevel: m.combatLevel,
    hitpoints: m.hitpoints,
    attackLevel: m.attackLevel,
    strengthLevel: m.strengthLevel,
    defenceLevel: m.defenceLevel,
    magicLevel: m.magicLevel,
    rangedLevel: m.rangedLevel,
    attackSpeed: m.attackSpeed,
    attackStyle: m.attackStyle,
    maxHit: m.maxHit,
    attackBonus: m.attackBonus,
    strengthBonus: m.strengthBonus,
    magicAttackBonus: m.magicAttackBonus,
    magicDamageBonus: m.magicDamageBonus,
    rangedAttackBonus: m.rangedAttackBonus,
    rangedStrengthBonus: m.rangedStrengthBonus,
    stabDefence: m.stabDefence,
    slashDefence: m.slashDefence,
    crushDefence: m.crushDefence,
    magicDefence: m.magicDefence,
    lightRangedDefence: m.lightRangedDefence,
    standardRangedDefence: m.standardRangedDefence,
    heavyRangedDefence: m.heavyRangedDefence,
    flatArmour: m.flatArmour,
    elementalWeaknessType: m.elementalWeaknessType,
    elementalWeaknessPercent: m.elementalWeaknessPercent,
    slayerLevel: m.slayerLevel,
    slayerXp: m.slayerXp,
    slayerCategory: m.slayerCategory,
    assignedBy: m.assignedBy ?? [],
    immuneToPoison: m.immuneToPoison,
    immuneToVenom: m.immuneToVenom,
    immuneToCannon: m.immuneToCannon,
    immuneToThrall: m.immuneToThrall,
    immuneToBurn: m.immuneToBurn,
    freezeResistance: m.freezeResistance,
    isMembers: m.isMembers,
    aggressive: m.aggressive,
    poisonous: typeof m.poisonous === "boolean" ? JSON.stringify(m.poisonous) : (m.poisonous ?? ""),
    size: m.size,
    attributes: m.attributes,
    xpBonus: m.xpBonus,
  };
}

function toMaterialRow(
  recipeId: number,
  direction: "input" | "output",
  mat: RecipeMaterial,
): Insertable<typeof recipeMaterial> {
  return {
    recipeId,
    direction,
    itemId: mat.id,
    quantity: mat.quantity,
    cost: mat.cost ?? null,
    notes: mat.notes ?? "",
    text: mat.text ?? "",
    subText: mat.subText ?? "",
  };
}

export async function buildDatabase(opts: BuildOptions = {}): Promise<BuildResult> {
  const dataDir = path.resolve(opts.dataDir ?? DEFAULT_DATA_DIR);
  const outPath = path.resolve(opts.outPath ?? DEFAULT_OUT_PATH);
  const log = opts.log ?? console.log;
  const skipped: Record<string, number> = {};
  const skip = (reason: string, n = 1) => {
    if (n > 0) skipped[reason] = (skipped[reason] ?? 0) + n;
  };

  await assertReplaceable(outPath);
  fs.mkdirSync(path.dirname(outPath), { recursive: true });

  log(`Reading JSON from ${dataDir}`);
  const items = readJsonFile<Item>(path.join(dataDir, "items/all-items.json"), log);
  const monsters = readJsonFile<Monster>(path.join(dataDir, "monsters/all-monsters.json"), log);
  const shops = readJsonFile<Shop>(path.join(dataDir, "items/all-shops.json"), log);
  const recipes = readJsonFile<Recipe>(path.join(dataDir, "items/all-recipes.json"), log);
  const sets = readJsonFile<ItemSetData>(path.join(dataDir, "items/all-sets.json"), log);
  const spawns = readJsonFile<ItemSpawn>(path.join(dataDir, "items/all-spawns.json"), log);

  // Built in memory, then written out with VACUUM INTO (compact, no -wal/-shm).
  const client: Client = createClient({ url: ":memory:" });
  try {
    await client.execute("PRAGMA foreign_keys = ON");
    for (const stmt of await outputSchemaDdl()) {
      await client.execute(stmt);
    }
    const db = drizzle(client);

    // One transaction on the client's own connection: client.transaction() /
    // db.transaction() would open a second connection, i.e. another
    // in-memory database.
    await client.execute("BEGIN");
    try {
      async function insertAll<T extends SQLiteTable>(table: T, rows: Insertable<T>[]) {
        for (let i = 0; i < rows.length; i += BATCH_SIZE) {
          await db
            .insert(table)
            .values(rows.slice(i, i + BATCH_SIZE))
            .run();
        }
      }

      if (items) {
        const { kept, duplicates } = dedupeById(items);
        skip("item: duplicate id", duplicates);
        await insertAll(item, kept.map(toItemRow));
        await insertAll(
          equipmentStats,
          kept
            .filter((it) => it.equipmentStats)
            .map((it) => ({ itemId: it.id, ...it.equipmentStats! })),
        );
        skip(
          "equipment_stats: item id was a duplicate",
          items.filter((it) => it.equipmentStats).length -
            kept.filter((it) => it.equipmentStats).length,
        );
      }

      if (sets) {
        const { kept, duplicates } = dedupeById(sets);
        skip("item_set: duplicate id", duplicates);
        await insertAll(
          itemSet,
          kept.map((s) => ({ id: s.id, name: s.name })),
        );
        const components = kept.flatMap((s) =>
          (s.componentIds ?? []).map((itemId) => ({ setId: s.id, itemId })),
        );
        const valid = components.filter((c) => c.itemId != null);
        skip("set_component: null item id", components.length - valid.length);
        await insertAll(setComponent, valid);
      }

      if (spawns) {
        await insertAll(
          itemSpawn,
          spawns.map((s) => ({
            itemId: s.id,
            name: s.name ?? "",
            quantity: s.quantity,
            x: s.x,
            y: s.y,
            plane: s.plane,
            location: s.location ?? "",
            members: s.members,
          })),
        );
      }

      if (shops) {
        await insertAll(
          shop,
          shops.map((s, i) => ({
            id: i + 1,
            name: s.name ?? "",
            pageId: s.pageId,
            sellPercent: s.sellPercent,
            buyPercent: s.buyPercent,
            buyChangePercent: s.buyChangePercent,
            location: s.location ?? "",
            owner: s.owner ?? "",
            isMembers: s.isMembers ?? null,
            currency: s.currency ?? "",
            specialty: s.specialty ?? "",
          })),
        );
        await insertAll(
          shopItem,
          shops.flatMap((s, i) =>
            s.inventory.map((inv) => ({
              shopId: i + 1,
              itemId: inv.itemId,
              baseQuantity: inv.baseQuantity,
              restockTime: inv.restockTime,
              buyPrice: inv.buyPrice ?? null,
              sellPrice: inv.sellPrice ?? null,
              cost: inv.cost ?? null,
              isOnGrandExchange: inv.isOnGrandExchange ?? null,
            })),
          ),
        );
      }

      if (recipes) {
        await insertAll(
          recipe,
          recipes.map((r, i) => ({
            id: i + 1,
            name: r.name ?? "",
            notes: r.notes ?? "",
            facility: r.facility ?? "",
            members: r.members,
            ticks: r.ticks ?? null,
            ticksNote: r.ticksNote ?? "",
            toolIds: r.toolIds ?? [],
          })),
        );
        await insertAll(
          recipeSkill,
          recipes.flatMap((r, i) =>
            r.skills.map((sk) => ({
              recipeId: i + 1,
              name: sk.name,
              level: sk.lvl,
              boostable: sk.boostable,
              xp: sk.xp,
            })),
          ),
        );
        const materials: Insertable<typeof recipeMaterial>[] = [];
        recipes.forEach((r, i) => {
          for (const [direction, list] of [
            ["input", r.inputs],
            ["output", r.outputs],
          ] as const) {
            for (const mat of list) {
              if (mat == null) {
                skip(`recipe_material: null ${direction}`);
                continue;
              }
              materials.push(toMaterialRow(i + 1, direction, mat));
            }
          }
        });
        await insertAll(recipeMaterial, materials);
      }

      if (monsters) {
        const { kept, duplicates } = dedupeById(monsters);
        skip("monster: duplicate id", duplicates);
        const keptSet = new Set(kept);
        const dropped = monsters.filter((m) => !keptSet.has(m));
        skip(
          "monster_drop: monster id was a duplicate",
          dropped.reduce((n, m) => n + (m.drops?.length ?? 0), 0),
        );
        skip(
          "monster_drop_table: monster id was a duplicate",
          dropped.reduce((n, m) => n + (m.dropTables?.length ?? 0), 0),
        );
        await insertAll(monster, kept.map(toMonsterRow));
        await insertAll(
          monsterDrop,
          kept.flatMap((m) =>
            (m.drops ?? []).map((d) => ({
              monsterId: m.id,
              name: d.name ?? "",
              itemId: d.itemId ?? null,
              quantity: d.quantity ?? "",
              rarity: d.rarity ?? "",
            })),
          ),
        );
        await insertAll(
          monsterDropTable,
          kept.flatMap((m) =>
            (m.dropTables ?? []).map((dt) => ({
              monsterId: m.id,
              type: dt.type ?? "",
              rarity: dt.rarity ?? "",
              rolls: dt.rolls ?? "",
              combat: dt.combat ?? "",
              hitpoints: dt.hitpoints ?? "",
              boss: dt.boss ?? false,
              superior: dt.superior ?? false,
              chaosTalisman: dt.chaosTalisman ?? false,
              natureTalisman: dt.natureTalisman ?? false,
            })),
          ),
        );
      }
      await client.execute("COMMIT");
    } catch (err) {
      await client.execute("ROLLBACK");
      throw err;
    }

    const tables: Record<string, number> = {};
    const names = await client.execute(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY name",
    );
    for (const row of names.rows) {
      const name = String(row.name);
      const res = await client.execute(`SELECT count(*) AS n FROM "${name}"`);
      tables[name] = Number(res.rows[0].n);
    }

    // Re-check right before replacing: the guard above ran before the build.
    await assertReplaceable(outPath);
    removeDbFiles(outPath);
    await client.execute({ sql: "VACUUM INTO ?", args: [outPath] });

    return { outPath, tables, skipped };
  } finally {
    client.close();
  }
}

function parseArgs(argv: string[]): BuildOptions {
  const opts: BuildOptions = {};
  for (let i = 0; i < argv.length; i++) {
    const value = argv[i + 1];
    if (argv[i] === "--data" && value) {
      opts.dataDir = value;
      i++;
    } else if (argv[i] === "--out" && value) {
      opts.outPath = value;
      i++;
    } else {
      throw new Error(`Unknown argument: ${argv[i]} (expected --data <dir> or --out <file>)`);
    }
  }
  return opts;
}

async function main() {
  console.time("Total");
  const result = await buildDatabase(parseArgs(process.argv.slice(2)));
  for (const [table, n] of Object.entries(result.tables)) {
    console.log(`  ${table}: ${n} rows`);
  }
  for (const [reason, n] of Object.entries(result.skipped)) {
    console.log(`  skipped ${n} (${reason})`);
  }
  console.log(`Database built: ${result.outPath}`);
  console.timeEnd("Total");
}

// Run only when executed directly (`tsx scripts/build-database.ts`), not when imported by tests.
if (process.argv[1] && path.resolve(process.argv[1]) === path.resolve(__filename)) {
  main().catch((err) => {
    console.error("Failed to build database:", err);
    process.exit(1);
  });
}
