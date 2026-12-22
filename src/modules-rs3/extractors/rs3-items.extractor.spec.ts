import { rmSync } from "fs";
import { dirname } from "path";
import { afterAll, beforeEach, describe, expect, it, vi } from "vitest";
import { Item } from "../../types";
import { MODULES_FOLDER } from "../../constants/rs3-paths";
import { GELimitsModulePath } from "../../modules/extractors/items.extractor";
import { safeWriteFileSync } from "../../utils/safe-write";
import { Rs3PageContentDumper } from "../dumpers/rs3-page-content.dumper";
import { Rs3PageListDumper } from "../dumpers/rs3-page-list.dumper";
import { Rs3WikiRequestService } from "../wiki/rs3-wiki-request.service";
import { Rs3ItemsExtractor } from "./rs3-items.extractor";

// Point the RS3 data paths at an empty temp folder: no dumped GELimits module
// to fall back to, and nothing written to the repo's data/.
vi.mock("../../constants/rs3-paths", async () => {
  const { mkdtempSync } = await import("fs");
  const { join } = await import("path");
  const { tmpdir } = await import("os");
  const tmp = mkdtempSync(join(tmpdir(), "rs3-items-"));
  return { MODULES_FOLDER: `${tmp}/modules`, ALL_ITEMS: `${tmp}/all-items.json` };
});
vi.mock("../../utils/safe-write", () => ({ safeWriteFileSync: vi.fn() }));

// Tiny RS3 Module:GELimits/data.json.
const GE_LIMITS = JSON.stringify({
  "%LAST_UPDATE%": 1797700364,
  "%LAST_UPDATE_F%": "19 December 2026 17:12:44 (UTC)",
  "Abyssal whip": 10,
  "Super attack (4)": 2500,
  "Super attack (3)": 2500,
});

const PAGES: Record<number, { id: number; title: string; text: string }> = {
  1: {
    id: 1,
    title: "Abyssal whip",
    text: `{{Infobox Item
|name = Abyssal whip
|id = 4151
|members = Yes
|tradeable = Yes
|exchange = Yes
}}`,
  },
  2: {
    id: 2,
    title: "Super attack",
    text: `{{Infobox Item
|version1 = 4 dose
|version2 = 3 dose
|name1 = Super attack (4)
|name2 = Super attack (3)
|id1 = 2436
|id2 = 145
|tradeable = Yes
|exchange = Yes
}}`,
  },
  3: {
    id: 3,
    title: "Bucket",
    text: `{{Infobox Item
|name = Bucket
|id = 1925
|tradeable = No
}}`,
  },
};

function makeExtractor(rawModule: string | undefined, pageIds = [1, 2, 3]) {
  const pageList = { getPagesFromTag: vi.fn().mockResolvedValue(pageIds.map((id) => ({ id }))) };
  const pageContent = { getDBPageFromId: vi.fn(async (id: number) => PAGES[id]) };
  const wiki = { getRawText: vi.fn().mockResolvedValue(rawModule) };
  const extractor = new Rs3ItemsExtractor(
    pageList as unknown as Rs3PageListDumper,
    pageContent as unknown as Rs3PageContentDumper,
    wiki as unknown as Rs3WikiRequestService,
  );
  return { extractor, wiki };
}

const written = (): Item[] => JSON.parse(vi.mocked(safeWriteFileSync).mock.calls[0][1]);

describe("Rs3ItemsExtractor.extractAllItems", () => {
  beforeEach(() => vi.mocked(safeWriteFileSync).mockClear());
  afterAll(() => rmSync(dirname(MODULES_FOLDER), { recursive: true, force: true }));

  it("maps RS3 GE limits from Module:GELimits/data.json onto items", async () => {
    const { extractor, wiki } = makeExtractor(GE_LIMITS);
    await extractor.extractAllItems();

    expect(wiki.getRawText).toHaveBeenCalledWith(GELimitsModulePath, { action: "raw" });
    expect(written().map((i) => [i.name, i.id, i.limit])).toEqual([
      ["Abyssal whip", 4151, 10],
      ["Bucket", 1925, 0],
      ["Super attack (3)", 145, 2500],
      ["Super attack (4)", 2436, 2500],
    ]);
  });

  it("fails instead of writing limit-less items when GE limits are unavailable", async () => {
    const { extractor } = makeExtractor(undefined);
    await expect(extractor.extractAllItems()).rejects.toThrow(/GE limits unavailable/);
    expect(safeWriteFileSync).not.toHaveBeenCalled();
  });

  it("does not overwrite all-items.json with an empty result", async () => {
    const { extractor } = makeExtractor(GE_LIMITS, []);
    await extractor.extractAllItems();
    expect(safeWriteFileSync).not.toHaveBeenCalled();
  });
});

describe("Rs3ItemsExtractor lookups", () => {
  const current = {
    id: 5,
    name: "Helm",
    isInMainGame: true,
    isOnGrandExchange: false,
    isTradeable: false,
  } as Item;
  const historical = {
    id: 5,
    name: "Helm",
    historical: true,
    isInMainGame: true,
    isOnGrandExchange: true,
    isTradeable: true,
  } as Item;

  it("resolves ids and names to the current item, not a historical one", () => {
    const { extractor } = makeExtractor(GE_LIMITS);
    vi.spyOn(extractor, "getAllItems").mockReturnValue([historical, current]);
    expect(extractor.getItemById(5)).toBe(current);
    expect(extractor.getItemByName("Helm")).toBe(current);
    expect(extractor.getItemByName("Nope")).toBeNull();
  });
});
