import { Injectable, Logger } from "@nestjs/common";
import { existsSync, readFileSync } from "fs";
import { safeWriteFileSync } from "../../utils/safe-write";
import { ExtractReport, requireItemIndex } from "../../utils/extract-report";
import { ALL_MONSTERS, ALL_ITEMS } from "../../constants/paths";
import { DropTable, Monster, MonsterDrop, MonsterLocation } from "../../types";
import { PageContentDumper, PageListDumper } from "../dumpers";
import { ItemsExtractor } from "./items.extractor";
import { PageTags } from "../../constants/tags";
import { parseWikitext } from "../../utils/wikitext-parser";
import {
  findTemplates,
  flattenTemplates,
  parseTemplateFields,
  positionalParams,
} from "../../utils/brace-utils";
import {
  parseListValue,
  parseWikiIds,
  wikiBool,
  wikiId,
  wikiNumber,
  wikiString,
} from "../../utils/wiki-coercion";
import { expandDropTables } from "../../data/drop-tables";

const DROP_ROW_TEMPLATES = [
  "dropsline",
  "dropslineclue",
  "dropslineskill",
  "dropslinereward",
  "dropslineecumenical",
] as const;

function collectDropRowTemplates(
  parsed: ReturnType<typeof parseWikitext>,
): Array<Record<string, unknown>> {
  const all: Array<Record<string, unknown>> = [];
  for (const name of DROP_ROW_TEMPLATES) {
    all.push(...parsed.getTemplates(name));
  }
  return all;
}

function collectDropTables(parsed: ReturnType<typeof parseWikitext>): DropTable[] {
  const tables: DropTable[] = [];

  for (const rdt of parsed.getTemplates("raredroptable")) {
    tables.push({
      type: "rare_drop_table",
      rarity: String(rdt.rdtRarity ?? ""),
      rolls: rdt.rolls ? String(rdt.rolls) : undefined,
      chaosTalisman: rdt.chaostalisman === "yes",
      natureTalisman: rdt.naturetalisman === "yes",
    });
    if (rdt.gdtRarity) {
      tables.push({
        type: "gem_drop_table",
        rarity: String(rdt.gdtRarity),
        rolls: rdt.rolls ? String(rdt.rolls) : undefined,
        chaosTalisman: rdt.chaostalisman === "yes",
        natureTalisman: rdt.naturetalisman === "yes",
      });
    }
  }

  for (const gdt of parsed.getTemplates("gemdroptable")) {
    if (!tables.some((t) => t.type === "gem_drop_table")) {
      tables.push({
        type: "gem_drop_table",
        rarity: String(gdt.gdtRarity ?? ""),
        rolls: gdt.rolls ? String(gdt.rolls) : undefined,
        chaosTalisman: gdt.chaostalisman === "yes",
        natureTalisman: gdt.naturetalisman === "yes",
      });
    }
  }

  for (const herb of parsed.getTemplates("herbdroplines")) {
    tables.push({
      type: "herb_drop_table",
      rarity: String(herb.rarity ?? ""),
      rolls: herb.rolls ? String(herb.rolls) : undefined,
    });
  }

  for (const seed of parsed.getTemplates("rareseeddroplines")) {
    tables.push({
      type: "rare_seed_drop_table",
      rarity: String(seed.rarity ?? ""),
      rolls: seed.rolls ? String(seed.rolls) : undefined,
    });
  }

  for (const ws of parsed.getTemplates("wildernessslayerdroptable")) {
    tables.push({
      type: "wilderness_slayer_table",
      combat: String(ws.combat ?? ws["1"] ?? ""),
      hitpoints: String(ws.hitpoints ?? ws["2"] ?? ""),
      boss: ws.boss === "yes",
      superior: ws.superior === "yes",
    });
  }

  for (const wsc of parsed.getTemplates("wildernessslayercavedroptable")) {
    tables.push({
      type: "wilderness_slayer_cave_table",
      rarity: String(wsc["1"] ?? wsc.rarity ?? ""),
    });
  }

  for (const cat of parsed.getTemplates("catacombsdroptable")) {
    tables.push({
      type: "catacombs_table",
      hitpoints: String(cat.hitpoints ?? cat["1"] ?? ""),
      superior: cat.superior === "yes",
    });
  }

  for (const sup of parsed.getTemplates("superiordroptable")) {
    tables.push({
      type: "superior_table",
      rarity: String(sup["1"] ?? ""),
    });
  }

  for (const bn of parsed.getTemplates("birdnestdroptable")) {
    tables.push({
      type: "bird_nest_table",
      rarity: String(bn["1"] ?? bn.rarity ?? ""),
      rolls: bn.rolls ? String(bn.rolls) : undefined,
    });
  }

  for (const fossil of parsed.getTemplates("fossildroplines")) {
    tables.push({
      type: "fossil_table",
      rarity: String(fossil.access ?? fossil["1"] ?? ""),
    });
  }

  return tables;
}

function parsePoisonous(val: unknown): string | boolean {
  const lower = String(val ?? "")
    .toLowerCase()
    .trim();
  if (lower === "yes" || val === true) return true;
  if (lower === "no" || val === false) return false;
  return wikiString(val);
}

function parseImmunity(val: unknown): boolean {
  if (!val) return false;
  const lower = String(val).toLowerCase().trim();
  if (lower === "not immune") return false;
  if (lower === "immune") return true;
  return wikiBool(val);
}

/**
 * `x:2657,y:3341` (spaces tolerated, `y:` optional as in `x:1364,3186`),
 * possibly after other `key:value,` pairs (RS3 writes `npcid:6046,x:2841,y:3495`).
 */
const LOC_COORD_RE = /(?:^|,)\s*x\s*:\s*(\d+)\s*,\s*(?:y\s*:\s*)?(\d+)/i;

/**
 * A LocLine text value with footnotes dropped and inline templates flattened
 * (`[[Slayer Tower]] ({{FloorNumber|uk=1}})` -> `Slayer Tower`).
 */
function locLineText(raw: string): string {
  const noRefs = raw.replace(/<ref\b[^>]*\/>|<ref\b[^>]*>[\s\S]*?(?:<\/ref\s*>|$)/gi, "");
  return wikiString(flattenTemplates(noRefs))
    .replace(/\(\s*\)/g, "")
    .replace(/\s+/g, " ")
    .trim();
}

/**
 * Parses {{LocLine}} location blocks from raw monster page wikitext.
 * Uses brace-utils (rather than the wtf parser) because coordinate params
 * are positional `|x:2657,y:3341` chunks that don't map cleanly to named
 * template parameters. Brace-aware, so nested templates in a value
 * (`location = [[Slayer Tower]] ({{FloorNumber|uk=1}})`) no longer cut the
 * block short.
 */
export function parseMonsterLocations(pageText: string): MonsterLocation[] {
  const locations: MonsterLocation[] = [];
  for (const { body } of findTemplates(pageText, "LocLine")) {
    const fields = parseTemplateFields(body);
    const coordinates: Array<{ x: number; y: number }> = [];
    for (const param of positionalParams(body)) {
      const m = param.match(LOC_COORD_RE);
      if (m) coordinates.push({ x: Number(m[1]), y: Number(m[2]) });
    }

    const mtype = fields.mtype ?? "";
    const plane = /^\d+$/.test(fields.plane ?? "") ? Number(fields.plane) : undefined;
    locations.push({
      name: wikiString(fields.name ?? ""),
      location: locLineText(fields.location ?? ""),
      levels: fields.levels ?? "",
      members: wikiBool(fields.members ?? ""),
      mapId: wikiNumber(fields.mapid ?? ""),
      ...(plane !== undefined && { plane }),
      ...(mtype && { mtype }),
      coordinates,
    });
  }
  return locations;
}

const wikiToMonsterKeyMap: Record<string, keyof Monster> = {
  id: "id",
  name: "name",
  combat: "combatLevel",
  hitpoints: "hitpoints",
  att: "attackLevel",
  str: "strengthLevel",
  def: "defenceLevel",
  mage: "magicLevel",
  range: "rangedLevel",
  "attack speed": "attackSpeed",
  "attack style": "attackStyle",
  "max hit": "maxHit",
  size: "size",
  aggressive: "aggressive",
  poisonous: "poisonous",
  attributes: "attributes",
  elementalweaknesstype: "elementalWeaknessType",
  elementalweaknesspercent: "elementalWeaknessPercent",
  attbns: "attackBonus",
  strbns: "strengthBonus",
  amagic: "magicAttackBonus",
  mbns: "magicDamageBonus",
  arange: "rangedAttackBonus",
  rngbns: "rangedStrengthBonus",
  dstab: "stabDefence",
  dslash: "slashDefence",
  dcrush: "crushDefence",
  dmagic: "magicDefence",
  dlight: "lightRangedDefence",
  dstandard: "standardRangedDefence",
  dheavy: "heavyRangedDefence",
  flatarmour: "flatArmour",
  xpbonus: "xpBonus",
  members: "isMembers",
  slaylvl: "slayerLevel",
  slayxp: "slayerXp",
  cat: "slayerCategory",
  assignedby: "assignedBy",
  immunepoison: "immuneToPoison",
  immunevenom: "immuneToVenom",
  immunecannon: "immuneToCannon",
  immunethrall: "immuneToThrall",
  immuneburn: "immuneToBurn",
  freezeresistance: "freezeResistance",
  examine: "examine",
};

function wikiToMonsterKey(baseKey: string): keyof Monster | null {
  return wikiToMonsterKeyMap[baseKey] ?? null;
}

const asNumber = (v: unknown) => wikiNumber(v);
const asString = (v: unknown) => wikiString(v);
const asBool = (v: unknown) => wikiBool(v);

/**
 * How a versioned infobox value (`size2`, `attack speed3`, ...) is coerced,
 * for every field of {@link wikiToMonsterKeyMap} except `id` (handled
 * separately). Mirrors the base-version coercion in parseMonsterFromContent.
 */
export const MONSTER_VERSION_COERCERS: Record<string, (v: unknown) => unknown> = {
  name: (v) => String(v ?? ""),
  combat: asNumber,
  hitpoints: asNumber,
  att: asNumber,
  str: asNumber,
  def: asNumber,
  mage: asNumber,
  range: asNumber,
  "attack speed": asNumber,
  "attack style": asString,
  "max hit": asString,
  size: asNumber,
  aggressive: asBool,
  poisonous: parsePoisonous,
  attributes: asString,
  elementalweaknesstype: asString,
  elementalweaknesspercent: asNumber,
  attbns: asNumber,
  strbns: asNumber,
  amagic: asNumber,
  mbns: asNumber,
  arange: asNumber,
  rngbns: asNumber,
  dstab: asNumber,
  dslash: asNumber,
  dcrush: asNumber,
  dmagic: asNumber,
  dlight: asNumber,
  dstandard: asNumber,
  dheavy: asNumber,
  flatarmour: asNumber,
  xpbonus: asNumber,
  members: asBool,
  slaylvl: asNumber,
  slayxp: asNumber,
  cat: asString,
  assignedby: parseListValue,
  immunepoison: parseImmunity,
  immunevenom: parseImmunity,
  immunecannon: asBool,
  immunethrall: asBool,
  immuneburn: asString,
  freezeresistance: asNumber,
  examine: asString,
};

/** all-monsters.json order: id, then name, then the remaining fields. */
export function compareMonsters(a: Monster, b: Monster): number {
  return (
    a.id - b.id ||
    (a.name ?? "").localeCompare(b.name ?? "") ||
    JSON.stringify(a).localeCompare(JSON.stringify(b))
  );
}

/** Drops records identical in every field, keeping the first. */
function dedupeExact<T>(records: T[]): T[] {
  const seen = new Set<string>();
  return records.filter((r) => {
    const key = JSON.stringify(r);
    if (seen.has(key)) return false;
    seen.add(key);
    return true;
  });
}

export function parseMonsterFromContent(
  pageText: string,
  pageTitle: string,
  pageAliases: string[],
  itemLookup: (name: string) => { id: number } | null,
): Monster[] {
  const parsed = parseWikitext(pageText);
  const monsterData = parsed.getInfobox("monster");
  if (!monsterData) return [];

  const hasMultiple = Object.keys(monsterData).some((v) => v.endsWith("2"));

  const dropTemplates = collectDropRowTemplates(parsed);

  const drops: MonsterDrop[] = dropTemplates
    .map((t) => {
      const name = String(t.name ?? "");
      const itemId = itemLookup(name)?.id ?? null;
      return {
        name,
        itemId,
        quantity: String(t.quantity ?? ""),
        rarity: String(t.rarity ?? ""),
      };
    })
    .filter((d) => d.name);

  const dropTables = collectDropTables(parsed);

  const locations = parseMonsterLocations(pageText);

  const herbTemplate = parsed.getTemplates("herbdroplines")[0];
  const herbQuantity = herbTemplate?.quantity ? String(herbTemplate.quantity) : undefined;
  const expandedDrops = expandDropTables(dropTables, herbQuantity);

  const subTableDrops: MonsterDrop[] = expandedDrops.map((d) => ({
    name: d.name,
    itemId: itemLookup(d.name)?.id ?? null,
    quantity: String(d.quantity),
    rarity: d.rarity,
  }));

  const expandedNames = new Set(subTableDrops.map((d) => d.name));
  const uniqueDrops = drops.filter((d) => !expandedNames.has(d.name));
  const allDrops = [...uniqueDrops, ...subTableDrops];

  const baseMonster: Monster = {
    id: 0,
    name: pageTitle,
    aliases: pageAliases,
    combatLevel: wikiNumber(monsterData.combat),
    hitpoints: wikiNumber(monsterData.hitpoints),
    attackLevel: wikiNumber(monsterData.att),
    strengthLevel: wikiNumber(monsterData.str),
    defenceLevel: wikiNumber(monsterData.def),
    magicLevel: wikiNumber(monsterData.mage),
    rangedLevel: wikiNumber(monsterData.range),
    attackSpeed: wikiNumber(monsterData["attack speed"]),
    attackStyle: wikiString(monsterData["attack style"]),
    maxHit: wikiString(monsterData["max hit"]),
    size: wikiNumber(monsterData.size),
    aggressive: wikiBool(monsterData.aggressive),
    poisonous: parsePoisonous(monsterData.poisonous),
    attributes: wikiString(monsterData.attributes),
    elementalWeaknessType: wikiString(monsterData.elementalweaknesstype),
    elementalWeaknessPercent: wikiNumber(monsterData.elementalweaknesspercent),
    attackBonus: wikiNumber(monsterData.attbns),
    strengthBonus: wikiNumber(monsterData.strbns),
    magicAttackBonus: wikiNumber(monsterData.amagic),
    magicDamageBonus: wikiNumber(monsterData.mbns),
    rangedAttackBonus: wikiNumber(monsterData.arange),
    rangedStrengthBonus: wikiNumber(monsterData.rngbns),
    stabDefence: wikiNumber(monsterData.dstab),
    slashDefence: wikiNumber(monsterData.dslash),
    crushDefence: wikiNumber(monsterData.dcrush),
    magicDefence: wikiNumber(monsterData.dmagic),
    lightRangedDefence: wikiNumber(monsterData.dlight),
    standardRangedDefence: wikiNumber(monsterData.dstandard),
    heavyRangedDefence: wikiNumber(monsterData.dheavy),
    flatArmour: wikiNumber(monsterData.flatarmour),
    xpBonus: wikiNumber(monsterData.xpbonus),
    isMembers: wikiBool(monsterData.members),
    slayerLevel: wikiNumber(monsterData.slaylvl),
    slayerXp: wikiNumber(monsterData.slayxp),
    slayerCategory: wikiString(monsterData.cat),
    assignedBy: parseListValue(monsterData.assignedby),
    immuneToPoison: parseImmunity(monsterData.immunepoison),
    immuneToVenom: parseImmunity(monsterData.immunevenom),
    immuneToCannon: wikiBool(monsterData.immunecannon),
    immuneToThrall: wikiBool(monsterData.immunethrall),
    immuneToBurn: wikiString(monsterData.immuneburn),
    freezeResistance: wikiNumber(monsterData.freezeresistance),
    drops: allDrops,
    dropTables,
    locations,
    examine: monsterData.examine ?? "",
  };

  const candidateMonsters: Monster[] = [];

  if (hasMultiple) {
    let allVariants: Monster[] = [];
    Object.keys(monsterData).forEach((key: string) => {
      const candidateKey = key.match(/\d+$/);
      const endIndex = candidateKey ? Number(candidateKey[0]) : 0;
      const baseKey = key.replace(/\d+$/, "");
      if (key === baseKey || endIndex === 0) return;

      if (!allVariants[endIndex]) {
        allVariants[endIndex] = { ...baseMonster };
      }

      if (baseKey === "id") {
        // A version with its own id must not inherit the base version's flag.
        // An unparseable id yields 0, which drops the version below (as before).
        const { id, historical } = wikiId(monsterData[key]);
        allVariants[endIndex].id = id;
        if (historical) allVariants[endIndex].historical = true;
        else delete allVariants[endIndex].historical;
        return;
      }

      const coerce = MONSTER_VERSION_COERCERS[baseKey];
      const value: unknown = coerce ? coerce(monsterData[key]) : undefined;

      const fieldName = wikiToMonsterKey(baseKey);
      if (value !== undefined && value !== "" && fieldName) {
        (allVariants[endIndex] as unknown as Record<string, unknown>)[fieldName] = value;
      }
    });

    // Versions without their own idN fall back to the base `id`, like the
    // infobox switch does. Some multi-version pages (e.g. Great Olm) list every
    // id in the base `id` as a comma-separated list instead of id2/id3 keys:
    // spread those across the versions. A single base id is shared by every
    // version without its own (e.g. Deadman variants of one NPC id), instead of
    // dropping them all for lacking an id.
    const baseIds = parseWikiIds(monsterData.id);
    const hasVersionIds = Object.keys(monsterData).some((k) => /^id\d+$/.test(k));
    for (let i = 1; i < allVariants.length; i++) {
      const variant = allVariants[i];
      if (!variant || variant.id) continue;
      const fallback =
        baseIds.length === 1 ? baseIds[0] : !hasVersionIds ? baseIds[i - 1] : undefined;
      if (fallback) {
        variant.id = fallback.id;
        if (fallback.historical) variant.historical = true;
      }
    }

    allVariants = allVariants.filter((v) => v.id);
    candidateMonsters.push(...dedupeExact(allVariants));
  } else {
    const { id: monsterId, historical } = wikiId(monsterData.id);
    if (monsterId) {
      baseMonster.id = monsterId;
      if (historical) baseMonster.historical = true;
      candidateMonsters.push(baseMonster);
    }
  }

  return candidateMonsters;
}

@Injectable()
export class MonstersExtractor {
  private logger: Logger = new Logger(MonstersExtractor.name);

  private cachedMonsters: Monster[] | null = null;

  constructor(
    private itemExtractor: ItemsExtractor,
    private pageListDumper: PageListDumper,
    private readonly pageContentDumper: PageContentDumper,
  ) {}

  public async extractAllMonsters() {
    this.logger.log("Start: Extracting monsters");
    requireItemIndex(this.itemExtractor, "monsters", ALL_ITEMS);

    const monstersPage = await this.pageListDumper.getPagesFromTag(PageTags.MONSTER);
    const length = monstersPage.length;
    const monsters: Monster[] = [];
    let i = 0;
    const report = new ExtractReport("monsters", this.logger);
    for await (const page of monstersPage) {
      if (i++ % 100 === 0) {
        this.logger.debug(`Monsters: ${i}/${length}`);
      }
      const monstersFromPage = await report.forPage(page, () =>
        this.extractMonsterFromPageId(page.id),
      );
      monsters.push(...(monstersFromPage ?? []));
    }

    // Deterministic order (page order from the DB is not).
    monsters.sort(compareMonsters);
    if (monsters.length) {
      await safeWriteFileSync(ALL_MONSTERS, JSON.stringify(monsters));
    }

    report.write();
    this.logger.log("Done: Extracting monsters");
    return monsters;
  }

  public getAllMonsters(): Monster[] | null {
    if (!this.cachedMonsters) {
      const candidatePath = ALL_MONSTERS;
      if (!existsSync(candidatePath)) {
        return null;
      }

      const pageContent = readFileSync(candidatePath, "utf8");
      let parsed = null;
      try {
        parsed = JSON.parse(pageContent);
      } catch (e) {
        this.logger.log("all monsters has invalid content", e);
      }
      this.cachedMonsters = parsed;
    }

    return this.cachedMonsters;
  }

  private async extractMonsterFromPageId(pageId: number): Promise<Monster[]> {
    const page = await this.pageContentDumper.getDBPageFromId(pageId);
    if (!page) {
      this.logger.warn("Could not fetch page content from id", pageId);
      return [];
    }

    const lookup = (name: string) => this.itemExtractor.getItemByName(name);

    if (!page.text) {
      this.logger.warn("No text for monster", page.title, page.id);
      return [];
    }

    const monsters = parseMonsterFromContent(page.text, page.title, page.aliases || [], lookup);
    if (!monsters.length) {
      this.logger.warn("no id for monster", page.title, page.id);
    }
    return monsters;
  }
}
