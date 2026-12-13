import { parseWikiIds, wikiId } from "./wiki-coercion";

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

  it("matches wikiNumber when there is no hist id", () => {
    expect(wikiId("3105")).toEqual({ id: 3105, historical: false });
    expect(wikiId("2,7279")).toEqual({ id: 2, historical: false });
    expect(wikiId(undefined)).toEqual({ id: 0, historical: false });
  });
});
