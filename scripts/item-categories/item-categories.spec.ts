import { mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { describe, expect, it } from "vitest";

import { type EquipmentStats } from "../../src/types/item";
import { combatStyle } from "./context";
import { infoboxItemIds } from "./sources";
import {
  type TemplateCache,
  NAVBOX_DETECTOR,
  isNavboxSource,
  loadTemplateSources,
  staleTemplates,
  templatesFromCache,
  templatesFromExportXml,
} from "./templates";
import { extractLinks, normTitle, parseNavbox } from "./wikitext";

const NAVBOX = `{{Navbox
|name = Zulrah
|title = [[Zulrah]]
|gtitle1 = Monsters
|group1 =
* [[Zulrah]]
|gtitle2 = Signature drops
|gtype2 = subgroup
|group2 =
 {{Navbox
 |subgroup = yes
 |group1 =
  * {{plink|Zulrah's scales}}
  * {{plink|Tanzanite fang|txt=Fang}}
 |gtitle2 = Fangs
 |group2 =
  * {{plinkp|Magic fang}}
 }}
}}<noinclude>[[Category:Navbox]]</noinclude>`;

describe("parseNavbox", () => {
  it("keeps group paths through nested subgroup navboxes", () => {
    const nb = parseNavbox("Zulrah", NAVBOX)!;
    expect(nb.title).toBe("Zulrah");
    expect(nb.groups).toEqual([
      { path: ["Monsters"], links: ["Zulrah"] },
      { path: ["Signature drops"], links: ["Zulrah's scales", "Tanzanite fang"] },
      { path: ["Signature drops", "Fangs"], links: ["Magic fang"] },
    ]);
  });
});

describe("extractLinks / normTitle", () => {
  it("normalises titles and skips non-article namespaces", () => {
    expect(normTitle("abyssal_whip#Drops")).toBe("Abyssal whip");
    expect(
      extractLinks("[[File:X.png]] [[shark|Sharks]] {{plink|Rune arrow|pic=x}} [[Category:Food]]"),
    ).toEqual(["Rune arrow", "Shark"]);
  });
});

const stats = (o: Partial<EquipmentStats>): EquipmentStats => ({
  attackStab: 0,
  attackSlash: 0,
  attackCrush: 0,
  attackMagic: 0,
  attackRanged: 0,
  defendStab: 0,
  defendSlash: 0,
  defendCrush: 0,
  defendMagic: 0,
  defendRanged: 0,
  strength: 0,
  rangedStrength: 0,
  magicDamage: 0,
  prayer: 0,
  slot: "body",
  speed: 0,
  attackRange: 0,
  combatStyle: "",
  ...o,
});

describe("combatStyle", () => {
  it("classifies weapons by weapon category first", () => {
    expect(combatStyle(stats({ slot: "2h", combatStyle: "Bow", attackRanged: 70 }))).toBe("ranged");
    expect(
      combatStyle(stats({ slot: "weapon", combatStyle: "Powered Staff", attackMagic: 25 })),
    ).toBe("magic");
    expect(combatStyle(stats({ slot: "weapon", combatStyle: "Whip", attackSlash: 82 }))).toBe(
      "melee",
    );
  });

  it("classifies armour by its dominant bonus", () => {
    // Rune platebody: negative magic/ranged attack, pure defence → melee
    expect(
      combatStyle(stats({ attackMagic: -30, attackRanged: -10, defendStab: 82, defendSlash: 80 })),
    ).toBe("melee");
    // Black d'hide body
    expect(combatStyle(stats({ attackMagic: -15, attackRanged: 30, defendStab: 55 }))).toBe(
      "ranged",
    );
    // Mystic robe top
    expect(combatStyle(stats({ attackMagic: 20, defendMagic: 20 }))).toBe("magic");
    // Holy book–style prayer item
    expect(combatStyle(stats({ slot: "shield", prayer: 5 }))).toBe("prayer");
    expect(combatStyle(stats({ slot: "head" }))).toBe("none");
  });
});

describe("infoboxItemIds", () => {
  it("reads id params of the Infobox Item blocks only", () => {
    expect(infoboxItemIds("{{Infobox Item|id=4151}} {{Other|id=2}}")).toEqual([4151]);
    expect(
      infoboxItemIds("{{Infobox Item\n|id1 = 1, 3\n|id2 = 5\n}}\n{{Infobox Item|id = 7}}"),
    ).toEqual([1, 3, 5, 7]);
    expect(infoboxItemIds("{{infobox item|id = 9}}")).toEqual([9]);
    expect(infoboxItemIds("{{Infobox Monster|id=2}}")).toEqual([]);
  });
});

describe("template sources", () => {
  const cache: TemplateCache = {
    wiki: "https://oldschool.runescape.wiki",
    fetchedAt: "2026-12-21T00:00:00.000Z",
    templates: {
      "1": { title: "Zulrah", pageid: 1, revid: 10, navbox: true, text: NAVBOX },
      "2": { title: "Infobox Item", pageid: 2, revid: 20, navbox: false },
    },
  };

  it("detects navbox sources", () => {
    expect(isNavboxSource(NAVBOX)).toBe(true);
    expect(isNavboxSource("{{Infobox Item\n|name = x}}")).toBe(false);
    expect(isNavboxSource("<!-- maintained by x -->\n{{Navbox|group1=[[Shark]]}}")).toBe(true);
    expect(
      isNavboxSource("<noinclude>{{Documentation}}</noinclude>{{Navbox|group1=[[Shark]]}}"),
    ).toBe(true);
  });

  it("refetches non-navbox entries judged by an older detector", () => {
    const live = [
      { pageid: 1, revid: 10 },
      { pageid: 2, revid: 20 },
    ];
    expect(staleTemplates(cache, live)).toEqual([2]);
    expect(staleTemplates({ ...cache, detector: NAVBOX_DETECTOR }, live)).toEqual([]);
  });

  it("only refetches templates whose revision changed or that are new", () => {
    expect(
      staleTemplates(cache, [
        { pageid: 1, revid: 10 },
        { pageid: 2, revid: 21 },
        { pageid: 3, revid: 30 },
      ]),
    ).toEqual([2, 3]);
    expect(staleTemplates(null, [{ pageid: 1, revid: 10 }])).toEqual([1]);
  });

  it("reads navbox sources from the cache", () => {
    expect([...templatesFromCache(cache).keys()]).toEqual(["Zulrah"]);
  });

  it("reads ns 10 pages from a Special:Export dump", () => {
    const xml = `<mediawiki>
<page><title>Template:Zulrah</title><ns>10</ns><revision><text bytes="1">{{Navbox|title=&lt;b&gt;Z&amp;Z&lt;/b&gt;}}</text></revision></page>
<page><title>Zulrah</title><ns>0</ns><revision><text bytes="1">article</text></revision></page>
</mediawiki>`;
    expect([...templatesFromExportXml(xml)]).toEqual([["Zulrah", "{{Navbox|title=<b>Z&Z</b>}}"]]);
  });

  it("fails loudly when no template source exists", () => {
    const dir = mkdtempSync(path.join(tmpdir(), "item-categories-"));
    const file = path.join(dir, "templates.json");
    expect(() => loadTemplateSources(file, "")).toThrow(/npm run fetch:templates/);
    writeFileSync(file, JSON.stringify({ ...cache, templates: { "2": cache.templates["2"] } }));
    expect(() => loadTemplateSources(file, "")).toThrow(/no navbox sources/);
    writeFileSync(file, JSON.stringify(cache));
    expect(loadTemplateSources(file, "").templates.has("Zulrah")).toBe(true);
    expect(() => loadTemplateSources(file, path.join(dir, "missing.xml"))).toThrow(
      /does not exist/,
    );
    const xml = path.join(dir, "export.xml");
    writeFileSync(
      xml,
      "<mediawiki><page><title>Shark</title><ns>0</ns><text>x</text></page></mediawiki>",
    );
    expect(() => loadTemplateSources(file, xml)).toThrow(/no navbox/);
  });
});
