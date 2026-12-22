import {
  firstListNumber,
  parseWikiIds,
  parseWikiNumber,
  wikiBool,
  wikiId,
  wikiNumber,
  wikiString,
} from "./wiki-coercion";

describe("wikiNumber", () => {
  it.each<[unknown, number]>([
    // plain numbers
    ["82", 82],
    ["+82", 82],
    ["-15", -15],
    ["1.8", 1.8],
    ["0.5", 0.5],
    ["0", 0],
    [" 7 ", 7],
    [42, 42],
    [-3.5, -3.5],
    // thousands separators
    ["1,000", 1000],
    ["12,500", 12500],
    ["500,000", 500000],
    ["1,234,567", 1234567],
    ["7,003.5", 7003.5],
    ["-1,500", -1500],
    ["+2,000", 2000],
    [" 1,000 ", 1000],
    // other comma values are lists: first element
    ["2,3,4", 2],
    ["5, 10", 5],
    ["126, 139", 126],
    ["1,2345", 1],
    ["12,34", 12],
    ["1,000 (approx)", 1],
    // missing / invalid → fallback (0)
    [null, 0],
    [undefined, 0],
    ["", 0],
    ["   ", 0],
    ["invalid", 0],
    ["N/A", 0],
    ["?", 0],
    ["1-3", 0],
    ["1.5 kg", 0],
    ["Infinity", 0],
    [Number.NaN, 0],
    [Number.POSITIVE_INFINITY, 0],
  ])("wikiNumber(%j) → %j", (input, expected) => {
    expect(wikiNumber(input)).toBe(expected);
  });

  it.each<[unknown, number, number]>([
    ["", 1, 1],
    ["  ", -1, -1],
    [null, 100, 100],
    ["invalid", 7, 7],
    ["2,3,4", 100, 2],
    ["1,000", 5, 1000],
    ["0", 5, 0],
  ])("wikiNumber(%j, %j) → %j", (input, fallback, expected) => {
    expect(wikiNumber(input, fallback)).toBe(expected);
  });

  it("keeps NaN as a usable fallback", () => {
    expect(wikiNumber("", Number.NaN)).toBeNaN();
    expect(wikiNumber("?", Number.NaN)).toBeNaN();
  });
});

describe("parseWikiNumber", () => {
  it.each<[unknown, number | undefined]>([
    ["1,000", 1000],
    ["+5", 5],
    ["-3", -3],
    ["0.5", 0.5],
    [".5", 0.5],
    [12, 12],
    ["2,3,4", undefined],
    ["5, 10", undefined],
    ["", undefined],
    ["1.5 kg", undefined],
    ["1e3", undefined],
    ["0x10", undefined],
    [null, undefined],
    [true, undefined],
  ])("parseWikiNumber(%j) → %j", (input, expected) => {
    expect(parseWikiNumber(input)).toBe(expected);
  });
});

describe("firstListNumber", () => {
  it.each<[unknown, number]>([
    ["1234, 5678", 1234],
    ["100,102", 100],
    ["955,956,961", 955],
    ["3105", 3105],
    ["", 0],
    [" , 5", 0],
    ["abc,5", 0],
    [undefined, 0],
    [7, 7],
  ])("firstListNumber(%j) → %j", (input, expected) => {
    expect(firstListNumber(input)).toBe(expected);
  });

  it("uses the fallback", () => {
    expect(firstListNumber("", -1)).toBe(-1);
    expect(firstListNumber(null, -1)).toBe(-1);
  });
});

describe("wikiBool", () => {
  it.each<[unknown, boolean]>([
    [true, true],
    ["Yes", true],
    ["yes", true],
    ["YES", true],
    [false, false],
    ["No", false],
    ["no", false],
    ["Yes (members)", false],
    [0, false],
    [1, false],
    [null, false],
    [undefined, false],
    ["", false],
  ])("wikiBool(%j) → %j", (input, expected) => {
    expect(wikiBool(input)).toBe(expected);
  });

  it("returns the fallback only for missing values", () => {
    expect(wikiBool(undefined, true)).toBe(true);
    expect(wikiBool(null, true)).toBe(true);
    expect(wikiBool("", true)).toBe(true);
    expect(wikiBool("No", true)).toBe(false);
  });
});

describe("wikiString", () => {
  it.each<[unknown, string]>([
    ["plain text", "plain text"],
    ["  padded  ", "padded"],
    ["[[link]]", "link"],
    ["[[Target|Display]]", "Display"],
    ["see [[Lumbridge]] and [[Varrock|the city]]", "see Lumbridge and the city"],
    ["[[File:image.png]]", ""],
    ["[[File:image.png|thumb|caption]] text", "text"],
    ["[[File:Map.png|link=[[Varrock]]]] Varrock", "Varrock"],
    ["[[File:Map.png|A [[Varrock|city]] map]] after", "after"],
    ["[[File:Map.png|thumb|Press [ to rotate]] after", "after"],
    ["[[File:Map.png|a ] b]] after", "after"],
    ["''italic''", "italic"],
    ["'''bold'''", "bold"],
    ["'''''bold italic'''''", "bold italic"],
    ["a '''bold''' and ''italic'' word", "a bold and italic word"],
    ["'''don't''' stop", "don't stop"],
    ["Ami: \"''He didn't see the shark.''\"", 'Ami: "He didn\'t see the shark."'],
    ["''one''\n''two''", "one\ntwo"],
    ["the players' ''own'' items", "the players' own items"],
    [42, "42"],
    [null, ""],
    [undefined, ""],
  ])("wikiString(%j) → %j", (input, expected) => {
    expect(wikiString(input)).toBe(expected);
  });
});

describe("parseWikiIds", () => {
  it("flags hist-prefixed ids individually", () => {
    expect(parseWikiIds("7228,hist7219, hist7220")).toEqual([
      { id: 7228, historical: false },
      { id: 7219, historical: true },
      { id: 7220, historical: true },
    ]);
  });

  it("is case-insensitive and drops non-id tokens", () => {
    expect(parseWikiIds("Hist12, No, , 0, 34")).toEqual([
      { id: 12, historical: true },
      { id: 34, historical: false },
    ]);
    expect(parseWikiIds(undefined)).toEqual([]);
  });
});

describe("wikiId", () => {
  it("returns the numeric id of an all-historical value, flagged", () => {
    expect(wikiId("hist3217")).toEqual({ id: 3217, historical: true });
    expect(wikiId("hist7546, hist7547")).toEqual({ id: 7546, historical: true });
  });

  it("prefers the first current id when current and historical ids are mixed", () => {
    expect(wikiId("hist14168, 14169")).toEqual({ id: 14169, historical: false });
    expect(wikiId("7228,hist7219")).toEqual({ id: 7228, historical: false });
  });

  it("returns the first id when there is no hist id", () => {
    expect(wikiId("3105")).toEqual({ id: 3105, historical: false });
    expect(wikiId("2,7279")).toEqual({ id: 2, historical: false });
    expect(wikiId(undefined)).toEqual({ id: 0, historical: false });
  });

  it("reads thousands-shaped id lists as lists, not as one number", () => {
    expect(wikiId("100,102")).toEqual({ id: 100, historical: false });
    expect(wikiId("955,956,961")).toEqual({ id: 955, historical: false });
  });
});
