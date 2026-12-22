import { parseWikitext } from "../../utils/wikitext-parser";
import { parseMonsterFromContent } from "./monsters.extractor";
import { parseRecipeProperties } from "./recipes.extractor";

// Extractor-level regressions for wiki numbers with thousands separators
// ("500,000" used to read as 500) next to id lists that only look like them
// ("100,102" is two ids, not 100102).

describe("thousands separators in recipes", () => {
  // Shaped like the Crystal helm / Demonic throne recipes on the wiki.
  const text = [
    "{{Recipe",
    "|skill1 = Crafting|skill1lvl = 70|skill1exp = 2,000",
    "|skill2 = Smithing|skill2lvl = 70|skill2exp = 7,003.5",
    "|mat1 = Crystal armour seed|mat1quantity = 1",
    "|mat2 = Coins|mat2quantity = 500,000|mat2cost = 500,000",
    "|output1 = Crystal helm|output1quantity = 1",
    "|ticks = 4",
    "}}",
  ].join("\n");
  const ids: Record<string, number> = { "Crystal armour seed": 23956, "Crystal helm": 23971 };

  it("reads skill xp and material quantity/cost in full", () => {
    const [template] = parseWikitext(text).getTemplates("recipe") as Record<string, string>[];
    const recipe = parseRecipeProperties(template, (n) => (ids[n] ? { id: ids[n] } : null));

    expect(recipe!.skills.map((s) => s.xp)).toEqual([2000, 7003.5]);
    const coins = recipe!.inputs.find((m) => m.id === 995)!;
    expect(coins.quantity).toBe(500000);
    expect(coins.cost).toBe(500000);
  });
});

describe("thousands separators vs id lists in monsters", () => {
  const text = [
    "{{Infobox Monster",
    "|name = Rock Crab",
    "|id = 100,102",
    "|combat = 13",
    "|hitpoints = 1,000",
    "|slaylvl = 1",
    "|slayxp = 4,500",
    "}}",
  ].join("\n");

  it("keeps the first id of a comma list but reads stats in full", () => {
    const [monster] = parseMonsterFromContent(text, "Rock Crab", [], () => null);

    expect(monster.id).toBe(100);
    expect(monster.hitpoints).toBe(1000);
    expect(monster.slayerXp).toBe(4500);
    expect(monster.combatLevel).toBe(13);
  });
});
