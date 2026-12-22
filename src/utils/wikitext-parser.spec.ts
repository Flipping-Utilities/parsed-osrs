import { fillDroppedInfoboxParams, parseWikitext } from "./wikitext-parser";

describe("parseWikitext infobox template-valued params (P2-8)", () => {
  const page = `{{Infobox Item
|name = Test item
|value = {{Coins|5}}
|weight = {{Weight|0.5}}
|destroy = {{Mes|You destroy it.}}<!--No prompt-->
|examine = Shiny.{{sic}}
|id = 123
}}
{{Infobox Location
|name = Somewhere
|map = {{Map|x=1|y=2}}
|requirement = {{SCP|Ranged|40}}
}}`;

  it("fills params wtf drops from the raw wikitext", () => {
    const item = parseWikitext(page).getInfobox("item")!;
    expect(item.value).toBe("5");
    expect(item.weight).toBe("0.5");
    expect(item.destroy).toBe("You destroy it.");
    expect(item.name).toBe("Test item");
    expect(item.id).toBe("123");
  });

  it("leaves values of templates the parser renders on purpose alone", () => {
    const parsed = parseWikitext(page);
    expect(parsed.getInfobox("item")!.examine).toBe("Shiny.");
    const location = parsed.getAllInfoboxes().find((b) => b.type === "location")!.data;
    expect(location.map ?? "").toBe("");
    expect(location.requirement).toBe("Ranged 40");
  });

  it("does nothing when the raw infobox can't be identified", () => {
    const kv = { name: "A", other: "x" };
    expect(fillDroppedInfoboxParams(kv, [{ name: "A", value: "{{Coins|5}}" }])).toBe(kv);
  });

  it("does not override values wtf kept", () => {
    expect(
      fillDroppedInfoboxParams({ value: "7" }, [{ value: "{{Coins|5}}", weight: "{{Weight|1}}" }]),
    ).toEqual({ value: "7", weight: "1" });
  });
});

describe("parseWikitext getTemplates name matching", () => {
  it("matches spaced/underscored spellings of drop-row templates", () => {
    const parsed = parseWikitext(
      [
        "{{DropsLine|name=Bones|quantity=1|rarity=Always}}",
        "{{Drops_Line|name=Ashes|quantity=1|rarity=Always}}",
        "{{drops line|Coins|1/2|5}}",
      ].join("\n"),
    );
    const rows = parsed.getTemplates("dropsline");
    expect(rows.map((r) => r.name)).toEqual(["Bones", "Ashes", "Coins"]);
    expect(rows[2]).toMatchObject({ rarity: "1/2", quantity: "5" });
    expect(parsed.hasTemplate("DropsLine")).toBe(true);
  });
});
