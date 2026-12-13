import { loadTestPage, type TestPage } from "../../../test/test-utils";
import { TestPages } from "../../constants/test-pages";
import { parseNpcFromContent } from "./npcs.extractor";

describe("parseNpcFromContent", () => {
  it("parses Hans with id, race, options, and map position", () => {
    const page = loadTestPage(TestPages.Hans);
    const npcs = parseNpcFromContent(page.text, page.title, page.aliases);

    expect(npcs).toHaveLength(1);
    const hans = npcs[0];
    expect(hans.id).toBe(3105);
    expect(hans.name).toBe("Hans");
    expect(hans.members).toBe(false);
    expect(hans.race).toBe("Human");
    expect(hans.location).toBe("Lumbridge");
    expect(hans.gender).toBe("Male");
    expect(hans.options).toEqual(["Talk-to", "Age"]);
    expect(hans.examine).toBe("Servant of the Duke of Lumbridge.");
    expect(hans.leagueRegion).toBe("Misthalin");
    expect(hans.position).toEqual({ x: 3212, y: 3219 });
  });

  it("returns empty array for a page with no NPC infobox", () => {
    const page = loadTestPage(TestPages.StoneBowl);
    expect(parseNpcFromContent(page.text, page.title, page.aliases)).toEqual([]);
  });

  describe("historical (hist-prefixed) ids", () => {
    it("keeps a removed NPC with its numeric id and flags it historical", () => {
      const page = loadTestPage(TestPages.RangedCombatTutor);
      const npcs = parseNpcFromContent(page.text, page.title, page.aliases);

      expect(npcs).toHaveLength(1);
      expect(npcs[0].id).toBe(3217);
      expect(npcs[0].name).toBe("Ranged combat tutor");
      expect(npcs[0].historical).toBe(true);
    });

    it("uses the current id and no flag when an id list mixes current and hist ids", () => {
      const page = loadTestPage(TestPages.Traxi);
      const npcs = parseNpcFromContent(page.text, page.title, page.aliases);

      expect(npcs).toHaveLength(1);
      expect(npcs[0].id).toBe(7228);
      expect(npcs[0]).not.toHaveProperty("historical");
    });

    it("flags only the versions whose ids are all historical", () => {
      const page = loadTestPage(TestPages.DukeDog);
      const npcs = parseNpcFromContent(page.text, page.title, page.aliases);

      expect(npcs.map((n) => [n.id, n.name, n.historical ?? false])).toEqual([
        [14169, "Duke", false],
        [14148, "Stray dog", true],
        [14158, "Stray dog", true],
      ]);
    });

    it("does not flag current NPCs", () => {
      const page = loadTestPage(TestPages.Hans);
      expect(parseNpcFromContent(page.text, page.title, page.aliases)[0]).not.toHaveProperty(
        "historical",
      );
    });
  });
});
