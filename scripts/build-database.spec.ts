import { createClient } from "@libsql/client";
import * as fs from "fs";
import * as os from "os";
import * as path from "path";
import { assertReplaceable, buildDatabase, dedupeById } from "./build-database";

function writeJson(dir: string, rel: string, value: unknown) {
  const file = path.join(dir, rel);
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, JSON.stringify(value));
}

function baseItem(id: number, extra: Record<string, unknown> = {}) {
  return {
    id,
    name: `Item ${id}`,
    examine: "",
    aliases: [],
    isTradeable: true,
    isOnGrandExchange: true,
    isMembers: false,
    relatedItems: [],
    isStackable: false,
    isEquipable: false,
    value: 1,
    isAlchable: true,
    quest: "",
    isEdible: false,
    isBankable: true,
    isNoteable: true,
    stacksInBank: true,
    isPlaceholder: false,
    wornOptions: [],
    options: [],
    respawnTime: 0,
    geName: "",
    limit: 100,
    isInMainGame: true,
    ...extra,
  };
}

function baseMonster(id: number, drops: unknown[]) {
  return {
    id,
    name: `Monster ${id}`,
    examine: "",
    aliases: [],
    combatLevel: 1,
    hitpoints: 1,
    attackLevel: 1,
    strengthLevel: 1,
    defenceLevel: 1,
    magicLevel: 1,
    rangedLevel: 1,
    attackSpeed: 4,
    attackStyle: "",
    maxHit: "1",
    size: 1,
    aggressive: false,
    poisonous: false,
    attributes: "",
    elementalWeaknessType: "",
    elementalWeaknessPercent: 0,
    attackBonus: 0,
    strengthBonus: 0,
    magicAttackBonus: 0,
    magicDamageBonus: 0,
    rangedAttackBonus: 0,
    rangedStrengthBonus: 0,
    stabDefence: 0,
    slashDefence: 0,
    crushDefence: 0,
    magicDefence: 0,
    lightRangedDefence: 0,
    standardRangedDefence: 0,
    heavyRangedDefence: 0,
    flatArmour: 0,
    xpBonus: 2.5,
    isMembers: false,
    slayerLevel: 0,
    slayerXp: 12.5,
    slayerCategory: "",
    assignedBy: [],
    immuneToPoison: false,
    immuneToVenom: false,
    immuneToCannon: false,
    immuneToThrall: false,
    immuneToBurn: "",
    freezeResistance: 0,
    drops,
    dropTables: [],
    locations: [],
  };
}

// Files are opened through ATTACH on an in-memory connection: a libsql file
// connection keeps the file locked on Windows until garbage collection.
async function onFile(file: string, sql: string) {
  const client = createClient({ url: ":memory:" });
  try {
    await client.execute({ sql: "ATTACH DATABASE ? AS f", args: [file] });
    const rows = (await client.execute(sql)).rows;
    await client.execute("DETACH DATABASE f");
    return rows;
  } finally {
    client.close();
  }
}

describe("build-database", () => {
  // drizzle-kit/api (DDL generation) is a large bundle; load it once up front.
  beforeAll(async () => {
    await import("drizzle-kit/api");
  }, 120_000);

  let tmp: string;
  let dataDir: string;
  let outPath: string;

  beforeEach(() => {
    tmp = fs.mkdtempSync(path.join(os.tmpdir(), "build-db-"));
    dataDir = path.join(tmp, "data");
    outPath = path.join(tmp, "out", "wiki.sqlite");

    const stats = {
      attackStab: 1,
      attackSlash: 2,
      attackCrush: 3,
      attackMagic: 0,
      attackRanged: 0,
      defendStab: 0,
      defendSlash: 0,
      defendCrush: 0,
      defendMagic: 0,
      defendRanged: 0,
      strength: 5,
      rangedStrength: 0,
      magicDamage: 2.5,
      prayer: 0,
      slot: "weapon",
      speed: 4,
      attackRange: 1,
      combatStyle: "",
    };
    writeJson(dataDir, "items/all-items.json", [
      baseItem(1, { weight: 0.453, historical: true, equipmentStats: stats }),
      baseItem(1, { name: "Duplicate of 1", equipmentStats: stats }),
      baseItem(2, { name: undefined, isOnDmmGrandExchange: true }),
    ]);
    writeJson(dataDir, "items/all-recipes.json", [
      {
        members: true,
        ticks: null,
        toolIds: [],
        skills: [{ name: "Smithing", lvl: 1, boostable: true, xp: 6.2 }],
        inputs: [{ id: 1, quantity: 1 }, null],
        outputs: [{ id: 2, quantity: 0.5 }],
      },
    ]);
    writeJson(dataDir, "items/all-shops.json", [
      {
        name: "Shop",
        pageId: 9,
        sellPercent: 130,
        buyPercent: 40.5,
        buyChangePercent: 3,
        location: "Here",
        owner: "Bob",
        isMembers: null,
        currency: "",
        specialty: "",
        inventory: [{ itemId: 1, baseQuantity: 5, restockTime: 100, buyPrice: 3 }],
      },
    ]);
    writeJson(dataDir, "monsters/all-monsters.json", [
      baseMonster(10, [{ name: "Item 1", itemId: 1, quantity: "1", rarity: "Always" }]),
      baseMonster(10, [{ name: "Other", itemId: null, quantity: "1", rarity: "Rare" }]),
    ]);
  });

  afterEach(() => {
    fs.rmSync(tmp, { recursive: true, force: true });
  });

  it("dedupeById keeps the first record per id", () => {
    const { kept, duplicates } = dedupeById([
      { id: 1, v: "a" },
      { id: 2, v: "b" },
      { id: 1, v: "c" },
    ]);
    expect(kept.map((r) => r.v)).toEqual(["a", "b"]);
    expect(duplicates).toBe(1);
  });

  it("writes every row, skipping duplicate ids and null materials", async () => {
    const result = await buildDatabase({ dataDir, outPath, log: () => {} });

    expect(result.tables).toMatchObject({
      item: 2,
      equipment_stats: 1,
      recipe: 1,
      recipe_skill: 1,
      recipe_material: 2,
      shop: 1,
      shop_item: 1,
      monster: 1,
      monster_drop: 1,
      monster_drop_table: 0,
    });
    expect(result.skipped).toEqual({
      "item: duplicate id": 1,
      "equipment_stats: item id was a duplicate": 1,
      "recipe_material: null input": 1,
      "monster: duplicate id": 1,
      "monster_drop: monster id was a duplicate": 1,
    });
    expect(fs.readdirSync(path.dirname(outPath))).toEqual(["wiki.sqlite"]);

    const items = await onFile(
      outPath,
      "SELECT id, name, weight, historical, is_on_dmm_grand_exchange FROM f.item ORDER BY id",
    );
    expect(items.map((r) => ({ ...r }))).toEqual([
      { id: 1, name: "Item 1", weight: 0.453, historical: 1, is_on_dmm_grand_exchange: 0 },
      { id: 2, name: "", weight: null, historical: 0, is_on_dmm_grand_exchange: 1 },
    ]);
    const [stats] = await onFile(outPath, "SELECT magic_damage FROM f.equipment_stats");
    expect(stats.magic_damage).toBe(2.5);
    const [shopRow] = await onFile(outPath, "SELECT buy_percent, owner FROM f.shop");
    expect({ ...shopRow }).toEqual({ buy_percent: 40.5, owner: "Bob" });
  }, 60_000);

  it("replaces a previous snapshot", async () => {
    await buildDatabase({ dataDir, outPath, log: () => {} });
    const again = await buildDatabase({ dataDir, outPath, log: () => {} });
    expect(again.tables.item).toBe(2);
  }, 60_000);

  it("refuses to overwrite a scraper page store", async () => {
    fs.mkdirSync(path.dirname(outPath), { recursive: true });
    await onFile(outPath, "CREATE TABLE f.wiki_page (id INTEGER PRIMARY KEY)");

    await expect(assertReplaceable(outPath)).rejects.toThrow(/wiki_page/);
    await expect(buildDatabase({ dataDir, outPath, log: () => {} })).rejects.toThrow(/wiki_page/);
    const tables = await onFile(outPath, "SELECT name FROM f.sqlite_master WHERE type = 'table'");
    expect(tables.map((r) => r.name)).toEqual(["wiki_page"]);
  }, 60_000);
});
