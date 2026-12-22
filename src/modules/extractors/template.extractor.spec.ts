import { templateFileNames } from "./template.extractor";

describe("templateFileNames", () => {
  it("keeps plain stems and suffixes colliding names deterministically", () => {
    const record = {
      "infobox item": [1, 2, 3],
      "Infobox_Item": [1],
      "infobox-item": [1],
      clear: [1],
    };
    const names = templateFileNames(record);
    expect(names.get("infobox item")).toBe("infobox_item");
    expect(names.get("clear")).toBe("clear");
    const others = [names.get("Infobox_Item"), names.get("infobox-item")];
    for (const n of others) expect(n).toMatch(/^infobox_item__[0-9a-f]{8}$/);
    expect(new Set(names.values()).size).toBe(4);
    // Same input in another order: same mapping.
    const reversed = Object.fromEntries(Object.entries(record).reverse());
    expect(templateFileNames(reversed)).toEqual(names);
  });
});
