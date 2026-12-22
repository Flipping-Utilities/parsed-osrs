import { mkdtempSync, rmSync, writeFileSync } from "fs";
import { tmpdir } from "os";
import { join } from "path";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { Item } from "../../types";
import { sanitizeModuleFilename } from "../dumpers/module.dumper";
import {
  GELimitsModuleFile,
  GELimitsModulePath,
  buildItemIdMap,
  buildItemNameMap,
  loadGELimits,
  parseGELimits,
  parseItemFromWikiData,
} from "./items.extractor";

// Head of each wiki's Module:GELimits/data.json (same shape on both games).
const games = [
  {
    game: "osrs",
    module: `{
	"%LAST_UPDATE%": 1797740546,
	"%LAST_UPDATE_F%": "20 December 2026 04:22:26 (UTC)",
	"Abyssal whip": 70,
	"Rune platebody": 70
}`,
    whip: 70,
  },
  {
    game: "rs3",
    module: `{
	"%LAST_UPDATE%": 1797700364,
	"%LAST_UPDATE_F%": "19 December 2026 17:12:44 (UTC)",
	"Abyssal whip": 10,
	"Rune platebody": 100,
	"Super attack (3)": 2500,
	"Super attack (4)": 2500
}`,
    whip: 10,
  },
];

const item = (over: Partial<Item>): Item =>
  ({
    id: 1,
    name: "Thing",
    isInMainGame: true,
    isOnGrandExchange: false,
    isTradeable: false,
    ...over,
  }) as Item;

describe.each(games)("GE limits ($game)", ({ module, whip }) => {
  it("parses the module into name -> limit, without the metadata keys", () => {
    const limits = parseGELimits(module);
    expect(limits["Abyssal whip"]).toBe(whip);
    expect(Object.keys(limits).some((k) => k.startsWith("%"))).toBe(false);
  });

  it("maps the limit onto a single item by its (GE) name", () => {
    const limits = parseGELimits(module);
    const [whipItem] = parseItemFromWikiData(
      { name: "Abyssal whip", id: "4151", exchange: "Yes" },
      "Abyssal whip",
      "",
      [],
      limits,
    );
    expect(whipItem.limit).toBe(whip);

    const [unknown] = parseItemFromWikiData({ name: "Nope", id: "1" }, "Nope", "", [], limits);
    expect(unknown.limit).toBe(0);
  });

  it("loads from the wiki client and asks for the raw module", async () => {
    const wiki = { getRawText: vi.fn().mockResolvedValue(module) };
    const limits = await loadGELimits(wiki, "/does/not/exist", { warn: vi.fn() });
    expect(wiki.getRawText).toHaveBeenCalledWith(GELimitsModulePath, { action: "raw" });
    expect(limits["Rune platebody"]).toBeGreaterThan(0);
  });
});

describe("parseGELimits", () => {
  it.each([
    ["not JSON", "<html>error</html>"],
    ["an array", "[1, 2]"],
    ["an object without limits", '{"%LAST_UPDATE%": 1, "x": "y"}'],
  ])("throws on %s", (_label, text) => {
    expect(() => parseGELimits(text)).toThrow();
  });

  it("maps per-version names on a versioned item", () => {
    const limits = parseGELimits(games[1].module);
    const items = parseItemFromWikiData(
      {
        name: "Super attack",
        version1: "4 dose",
        version2: "3 dose",
        name1: "Super attack (4)",
        name2: "Super attack (3)",
        id1: "2436",
        id2: "145",
      },
      "Super attack",
      "",
      [],
      limits,
    );
    expect(items.map((i) => [i.name, i.limit])).toEqual([
      ["Super attack (4)", 2500],
      ["Super attack (3)", 2500],
    ]);
  });
});

describe("loadGELimits fallback", () => {
  let dir: string;
  let file: string;
  const logger = { warn: vi.fn() };
  beforeEach(() => {
    dir = mkdtempSync(join(tmpdir(), "gelimits-"));
    file = join(dir, GELimitsModuleFile);
  });
  afterEach(() => rmSync(dir, { recursive: true, force: true }));

  it("names the fallback file like the module dumper does", () => {
    expect(GELimitsModuleFile).toBe(sanitizeModuleFilename("Module:GELimits/data.json"));
  });

  it.each([
    ["empty", undefined],
    ["invalid", "<html>Too many requests</html>"],
  ])("uses the dumped module when the live fetch is %s", async (_label, live) => {
    writeFileSync(file, games[1].module);
    const wiki = { getRawText: vi.fn().mockResolvedValue(live) };
    const limits = await loadGELimits(wiki, file, logger);
    expect(limits["Abyssal whip"]).toBe(10);
    expect(logger.warn).toHaveBeenCalledWith(expect.stringContaining("19 December 2026"));
  });

  it("throws when the live fetch fails and there is no dumped module", async () => {
    const wiki = { getRawText: vi.fn().mockResolvedValue(undefined) };
    await expect(loadGELimits(wiki, file, logger)).rejects.toThrow(/GE limits unavailable/);
  });

  it("throws when the live fetch fails and the dumped module is invalid", async () => {
    writeFileSync(file, "{}");
    const wiki = { getRawText: vi.fn().mockResolvedValue(undefined) };
    await expect(loadGELimits(wiki, file, logger)).rejects.toThrow(/is invalid/);
  });
});

describe("buildItemIdMap", () => {
  it("keeps the current item over a historical one reusing its id, in either order", () => {
    const current = item({ id: 5, name: "Current" });
    const historical = item({ id: 5, name: "Old", historical: true });
    expect(buildItemIdMap([historical, current]).get(5)).toBe(current);
    expect(buildItemIdMap([current, historical]).get(5)).toBe(current);
  });

  it("still resolves an id only used by a historical item", () => {
    const historical = item({ id: 7, historical: true });
    expect(buildItemIdMap([historical]).get(7)).toBe(historical);
  });
});

describe("buildItemNameMap", () => {
  it("prefers a current item over a historical one, even one with better flags", () => {
    const historical = item({
      id: 1,
      name: "Helm",
      historical: true,
      isOnGrandExchange: true,
      isTradeable: true,
    });
    const current = item({ id: 2, name: "Helm" });
    expect(buildItemNameMap([historical, current]).get("Helm")).toBe(current);
    expect(buildItemNameMap([current, historical]).get("Helm")).toBe(current);
  });

  it("then prefers main game, GE and tradeable items", () => {
    const beta = item({ id: 1, name: "Sword", isInMainGame: false, isOnGrandExchange: true });
    const main = item({ id: 2, name: "Sword" });
    const ge = item({ id: 3, name: "Sword", isOnGrandExchange: true });
    expect(buildItemNameMap([beta, main, ge]).get("Sword")).toBe(ge);
  });

  it("keeps the first item on a tie", () => {
    const a = item({ id: 1, name: "Rock" });
    const b = item({ id: 2, name: "Rock" });
    expect(buildItemNameMap([a, b]).get("Rock")).toBe(a);
  });
});
