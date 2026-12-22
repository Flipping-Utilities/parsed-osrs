import { loadTestPage, type TestPage } from "../../../test/test-utils";
import { TestPages } from "../../constants/test-pages";
import { parseShopFromContent, parseStorePrice } from "./shops.extractor";

const KNOWN_ITEMS: Record<string, { id: number }> = {
  "Leather body": { id: 1129 },
  "Hardleather body": { id: 1131 },
  "Studded body": { id: 1133 },
  "Leather chaps": { id: 1095 },
  "Studded chaps": { id: 1097 },
  Coif: { id: 1169 },
  "Leather cowl": { id: 1167 },
  "Leather vambraces": { id: 1063 },
  "Pot of flour": { id: 1933 },
  "Raw beef": { id: 2132 },
  Cabbage: { id: 1965 },
  Banana: { id: 1963 },
  Redberries: { id: 1951 },
  Bread: { id: 2309 },
  "Chocolate bar": { id: 1973 },
  Cheese: { id: 1985 },
  Tomato: { id: 1982 },
  Potato: { id: 1942 },
};

describe("parseShopFromContent", () => {
  const aaronPage = loadTestPage(TestPages.AaronsArcheryAppendages);
  const unusedShopsPage = loadTestPage(TestPages.UnusedShops);

  const itemLookup = (name: string) => KNOWN_ITEMS[name] || null;

  it("parses Aaron's Archery Appendages using real fixture data", () => {
    const shop = parseShopFromContent(aaronPage.text, aaronPage.title, aaronPage.id, itemLookup);

    expect(shop).not.toBeNull();
    expect(shop!.name).toBe("Aaron's Archery Appendages.");
    expect(shop!.pageId).toBe(29644);
    expect(shop!.sellPercent).toBe(1);
    expect(shop!.buyPercent).toBe(0.5);
    expect(shop!.buyChangePercent).toBe(0.01);
    expect(shop!.inventory).toHaveLength(8);
    expect(shop!.inventory).toEqual([
      { itemId: 1129, baseQuantity: 10, restockTime: 50 },
      { itemId: 1131, baseQuantity: 10, restockTime: 60 },
      { itemId: 1133, baseQuantity: 10, restockTime: 70 },
      { itemId: 1095, baseQuantity: 20, restockTime: 50 },
      { itemId: 1097, baseQuantity: 15, restockTime: 80 },
      { itemId: 1169, baseQuantity: 10, restockTime: 50 },
      { itemId: 1167, baseQuantity: 10, restockTime: 70 },
      { itemId: 1063, baseQuantity: 10, restockTime: 150 },
    ]);
  });

  it("parses Unused shops with first table multipliers from real fixture data", () => {
    const shop = parseShopFromContent(
      unusedShopsPage.text,
      unusedShopsPage.title,
      unusedShopsPage.id,
      itemLookup,
    );

    expect(shop).not.toBeNull();
    expect(shop!.name).toBe("Unused shops");
    expect(shop!.pageId).toBe(333174);
    expect(shop!.sellPercent).toBe(1);
    expect(shop!.buyPercent).toBe(0.7);
    expect(shop!.buyChangePercent).toBe(0.01);
    expect(shop!.inventory).toEqual([
      { itemId: 1933, baseQuantity: 3, restockTime: 100 },
      { itemId: 2132, baseQuantity: 1, restockTime: 100 },
      { itemId: 1965, baseQuantity: 3, restockTime: 100 },
      { itemId: 1963, baseQuantity: 3, restockTime: 100 },
      { itemId: 1951, baseQuantity: 1, restockTime: 100 },
      { itemId: 2309, baseQuantity: 0, restockTime: 100 },
      { itemId: 1973, baseQuantity: 1, restockTime: 95 },
      { itemId: 1985, baseQuantity: 3, restockTime: 100 },
      { itemId: 1982, baseQuantity: 3, restockTime: 100 },
      { itemId: 1942, baseQuantity: 1, restockTime: 100 },
    ]);
  });

  it("skips items that are not present in the lookup map", () => {
    const narrowLookup = (name: string) => {
      const knownSubset: Record<string, { id: number }> = {
        "Pot of flour": { id: 1933 },
        Cheese: { id: 1985 },
      };
      return knownSubset[name] || null;
    };

    const shop = parseShopFromContent(
      unusedShopsPage.text,
      unusedShopsPage.title,
      unusedShopsPage.id,
      narrowLookup,
    );

    expect(shop).not.toBeNull();
    expect(shop!.inventory).toEqual([
      { itemId: 1933, baseQuantity: 3, restockTime: 100 },
      { itemId: 1985, baseQuantity: 3, restockTime: 100 },
    ]);
  });

  it("returns null for non-shop page", () => {
    const nonShopPage = loadTestPage(TestPages.StoneBowl);
    const shop = parseShopFromContent(
      nonShopPage.text,
      nonShopPage.title,
      nonShopPage.id,
      itemLookup,
    );
    expect(shop).toBeNull();
  });

  it("parses Farming shops with hidebuy/hidestock/hiderestock format", () => {
    const farmingPage = loadTestPage(TestPages.FarmingShops);
    const farmingLookup = (name: string) => {
      const items: Record<string, { id: number }> = {
        "Plant cure": { id: 6036 },
        Compost: { id: 6032 },
        Rake: { id: 5341 },
        "Empty plant pot": { id: 5350 },
        "Watering can": { id: 5339 },
        "Gardening trowel": { id: 5325 },
        "Seed dibber": { id: 5343 },
      };
      return items[name] || null;
    };
    const shop = parseShopFromContent(
      farmingPage.text,
      farmingPage.title,
      farmingPage.id,
      farmingLookup,
    );
    expect(shop).not.toBeNull();
    expect(shop!.name).toBe("Farming shops");
    expect(shop!.pageId).toBe(22523);
    expect(shop!.sellPercent).toBe(0);
    expect(shop!.buyPercent).toBe(0);
    expect(shop!.buyChangePercent).toBe(0);
    expect(shop!.inventory.length).toBeGreaterThan(0);
  });

  describe("shop metadata enrichment", () => {
    const lumbridgeLookup = (name: string) => {
      const items: Record<string, { id: number }> = {
        Pot: { id: 1931 },
        Jug: { id: 1935 },
        "Empty jug pack": { id: 20330 },
        Shears: { id: 1735 },
        Bucket: { id: 1925 },
        "Empty bucket pack": { id: 20331 },
      };
      return items[name] || null;
    };

    it("parses Infobox Shop metadata (location, owner, members, specialty)", () => {
      const page = loadTestPage(TestPages.LumbridgeGeneralStore);
      const shop = parseShopFromContent(page.text, page.title, page.id, lumbridgeLookup);

      expect(shop).not.toBeNull();
      expect(shop!.location).toBe("Lumbridge");
      expect(shop!.owner).toBe("Shop keeper, Shop assistant");
      expect(shop!.isMembers).toBe(false);
      expect(shop!.specialty).toBe("General store");
      // No currency specified on this shop
      expect(shop!.currency).toBe("");
    });

    it("captures per-item gemw flag from StoreLine", () => {
      const page = loadTestPage(TestPages.LumbridgeGeneralStore);
      const shop = parseShopFromContent(page.text, page.title, page.id, lumbridgeLookup);

      expect(shop).not.toBeNull();
      const jugPack = shop!.inventory.find((i) => i.itemId === 20330);
      expect(jugPack).toBeDefined();
      expect(jugPack!.isOnGrandExchange).toBe(false);

      // Items without an explicit gemw param do not carry the flag
      const pot = shop!.inventory.find((i) => i.itemId === 1931);
      expect(pot).toBeDefined();
      expect(pot!.isOnGrandExchange).toBeUndefined();
    });
  });
});

describe("TzHaar shops and tabbed price tables", () => {
  const page = loadTestPage(TestPages.TzhaarHurLekOreAndGemStore);
  const items: Record<string, number> = {
    "Uncut onyx": 6571,
    "Silver ore": 442,
    "Onyx bolt tips": 9194,
  };
  const lookup = (name: string) => (items[name] ? { id: items[name] } : null);

  it("reads {{Tzhaar shop row}} rows into the inventory", () => {
    const shop = parseShopFromContent(page.text, page.title, page.id, lookup);

    expect(shop).not.toBeNull();
    expect(shop!.currency).toBe("Tokkul");
    expect(shop!.sellPercent).toBe(1.5);
    expect(shop!.buyPercent).toBe(0.15);
    expect(shop!.inventory).toEqual([
      { itemId: 442, baseQuantity: 0, restockTime: 100 },
      { itemId: 6571, baseQuantity: 1, restockTime: 100 },
      { itemId: 9194, baseQuantity: 50, restockTime: 100 },
    ]);
  });

  it("puts later tabber tabs in variants instead of duplicating the inventory", () => {
    const shop = parseShopFromContent(page.text, page.title, page.id, lookup);

    expect(shop!.variants).toHaveLength(1);
    expect(shop!.variants![0]).toMatchObject({
      name: "Karamja gloves",
      sellPercent: 1.3,
      buyPercent: 0.35,
      buyChangePercent: 0.02,
      currency: "Tokkul",
    });
    expect(shop!.variants![0].inventory.map((i) => i.itemId)).toEqual([442, 6571, 9194]);
  });

  it("does not add variants for pages without a tabber", () => {
    const aaron = loadTestPage(TestPages.AaronsArcheryAppendages);
    const shop = parseShopFromContent(aaron.text, aaron.title, aaron.id, () => null);
    expect(shop!.variants).toBeUndefined();
  });
});

describe("explicit StoreLine prices", () => {
  const text = [
    "{{StoreTableHead|sellmultiplier=1000|buymultiplier=600|delta=10}}",
    "{{StoreLine|name=Rope|stock=5|restock=100|sell=1,300|buy=N/A}}",
    "{{StoreLine|name=Bucket|stock=5|restock=100|sell=2|buy=95,000}}",
    "{{StoreLine|name=Pot|stock=5|restock=100|sell={{GEP|Pot}}}}",
    "{{StoreTableBottom}}",
  ].join("\n");
  const ids: Record<string, number> = { Rope: 954, Bucket: 1925, Pot: 1931 };

  it("captures sell= and buy= overrides, including thousands separators", () => {
    const shop = parseShopFromContent(text, "Test shop", 1, (n) =>
      ids[n] ? { id: ids[n] } : null,
    );
    expect(shop!.inventory).toEqual([
      { itemId: 954, baseQuantity: 5, restockTime: 100, sellPrice: 1300 },
      { itemId: 1925, baseQuantity: 5, restockTime: 100, sellPrice: 2, buyPrice: 95000 },
      { itemId: 1931, baseQuantity: 5, restockTime: 100 },
    ]);
  });

  it("parseStorePrice ignores non-numeric values", () => {
    expect(parseStorePrice("N/A")).toBeUndefined();
    expect(parseStorePrice("")).toBeUndefined();
    expect(parseStorePrice(undefined)).toBeUndefined();
    expect(parseStorePrice("{{GEP|Pot}}")).toBeUndefined();
    expect(parseStorePrice("1,300")).toBe(1300);
    expect(parseStorePrice("0")).toBe(0);
  });

  it("parseStorePrice only accepts whole non-negative amounts", () => {
    expect(parseStorePrice(" 99,000 ")).toBe(99000);
    expect(parseStorePrice("-1")).toBeUndefined();
    expect(parseStorePrice("4.99")).toBeUndefined();
    expect(parseStorePrice("1000;200")).toBeUndefined();
    expect(parseStorePrice("5, 10")).toBeUndefined();
    expect(parseStorePrice("220 each role")).toBeUndefined();
  });

  it("reads thousands-separated stock and cost in full", () => {
    const shop = parseShopFromContent(
      [
        "{{StoreTableHead|sellmultiplier=1000|buymultiplier=600|delta=10}}",
        "{{StoreLine|name=Rope|stock=1,000|restock=1,200|cost=12,500}}",
        "{{StoreTableBottom}}",
      ].join("\n"),
      "Test shop",
      1,
      (n) => (n === "Rope" ? { id: 954 } : null),
    );
    expect(shop!.inventory).toEqual([
      { itemId: 954, baseQuantity: 1000, restockTime: 1200, cost: 12500 },
    ]);
  });
});
