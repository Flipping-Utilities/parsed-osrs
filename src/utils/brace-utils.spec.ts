import {
  extractTemplate,
  findTemplateEnd,
  findTemplates,
  flattenTemplates,
  hasTemplate,
  normalizeTemplateName,
  parseTemplateFields,
  positionalParams,
  replaceTemplates,
  splitTemplateParams,
  templateNamesMatch,
} from "./brace-utils";

describe("normalizeTemplateName / templateNamesMatch", () => {
  it("ignores first-letter case and treats _ as a space", () => {
    expect(normalizeTemplateName(" quest_details ")).toBe("Quest details");
    expect(templateNamesMatch("gone", "Gone")).toBe(true);
    expect(templateNamesMatch("drops_line", "Drops line")).toBe(true);
  });

  it("keeps the rest of the name case-sensitive", () => {
    expect(templateNamesMatch("Quest Details", "Quest details")).toBe(false);
  });
});

describe("findTemplateEnd", () => {
  it("closes nested templates in order", () => {
    const text = "{{outer {{inner}} text}} tail";
    expect(findTemplateEnd(text, 0)).toBe(text.indexOf(" tail"));
  });

  it("counts {{{param}}} as one construct", () => {
    const text = "{{Foo|{{{1}}}}} tail";
    expect(findTemplateEnd(text, 0)).toBe(text.indexOf(" tail"));
    const withDefault = "{{Foo|a={{{name|{{Bar}}}}}}}!";
    expect(findTemplateEnd(withDefault, 0)).toBe(withDefault.length - 1);
  });

  it("ignores braces inside comments and nowiki", () => {
    const text = "{{Foo|a=<!-- }} -->b|c=<nowiki>}}</nowiki>}}!";
    expect(findTemplateEnd(text, 0)).toBe(text.length - 1);
  });

  it("returns -1 when unclosed", () => {
    expect(findTemplateEnd("{{Foo|bar", 0)).toBe(-1);
  });
});

describe("findTemplates / hasTemplate / extractTemplate", () => {
  const text =
    "{{gone|date=2020}} {{Gone}} {{Gone fishing}} <!-- {{Gone|x}} --> {{Infobox_Item|id=1}}";

  it("matches names like MediaWiki, with or without params", () => {
    const found = findTemplates(text, "Gone");
    expect(found.map((t) => [t.name, t.hasParams, t.body])).toEqual([
      ["gone", true, "date=2020"],
      ["Gone", false, ""],
    ]);
    expect(hasTemplate(text, "Infobox Item")).toBe(true);
    expect(hasTemplate(text, "Beta")).toBe(false);
  });

  it("only compares the whole name case-insensitively when asked", () => {
    expect(findTemplates(text, "infobox item")).toHaveLength(0);
    expect(findTemplates(text, "infobox item", { ignoreCase: true })).toHaveLength(1);
  });

  it("does not treat {{{params}}} as templates", () => {
    expect(findTemplates("{{{Gone|x}}}", "Gone")).toHaveLength(0);
  });

  it("extractTemplate keeps returning only bodies of templates with params", () => {
    expect(extractTemplate(text, "Gone")).toEqual(["date=2020"]);
    expect(extractTemplate("{{quest details\n|start = A\n}}", "Quest details")).toEqual([
      "start = A\n",
    ]);
  });
});

describe("splitTemplateParams", () => {
  it("respects nested templates and links", () => {
    expect(splitTemplateParams("start = A | items = [[Egg|eggs]] | note = {{SCP|X|1}}")).toEqual([
      "start = A ",
      " items = [[Egg|eggs]] ",
      " note = {{SCP|X|1}}",
    ]);
  });

  it("ignores pipes inside tables, comments, refs and nowiki", () => {
    const body = [
      "a = <!-- x | y -->1",
      "b = 2<ref>see [https://x y] | z</ref>",
      'c = 3<ref name="n" />',
      "d = <nowiki>|</nowiki>",
      "e = \n{| class=wikitable\n|-\n| x || y\n|}\n",
      "f = {{{1|default}}}",
    ].join("|");
    expect(splitTemplateParams(body).map((p) => p.split("=")[0].trim())).toEqual([
      "a",
      "b",
      "c",
      "d",
      "e",
      "f",
    ]);
  });
});

describe("parseTemplateFields", () => {
  it("numbers positional params like MediaWiki and keeps named ones", () => {
    expect(parseTemplateFields("x:1,y:2| name = Boar |x:3,y:4|{{SCP|a|link=yes}}")).toEqual({
      "1": "x:1,y:2",
      name: "Boar",
      "2": "x:3,y:4",
      "3": "{{SCP|a|link=yes}}",
    });
  });

  it("drops HTML comments from keys and values", () => {
    const body = "developer = Ian Gower<!--\n|qa= Daniel G-->|<!-- x -->name = A";
    expect(parseTemplateFields(body)).toEqual({
      developer: "Ian Gower",
      name: "A",
    });
  });

  it("lets an explicit named param win over the positional one", () => {
    expect(parseTemplateFields("1=named|positional")).toEqual({ "1": "named" });
  });

  it("splits key/value on the first top-level =", () => {
    expect(parseTemplateFields("text = a=b|{{X|k=v}}=no")).toEqual({
      text: "a=b",
      "{{x|k=v}}": "no",
    });
  });

  it("positionalParams lists unnamed params only", () => {
    expect(positionalParams("name = A|x:1,y:2| x:3, y:4 ")).toEqual(["x:1,y:2", "x:3, y:4"]);
  });
});

describe("flattenTemplates", () => {
  it("replaces templates by their positional params and drops comments", () => {
    expect(flattenTemplates("{{Mes|You destroy it.}}<!--No prompt-->")).toBe("You destroy it.");
    expect(flattenTemplates("{{SCP|Ranged|40|link=yes}}")).toBe("Ranged 40");
    expect(flattenTemplates("{{Coins|5}}")).toBe("5");
    expect(flattenTemplates("{{Null name}}")).toBe("");
    expect(flattenTemplates("Fairy ring {{Fairycode|{{Upper|blr}}}}")).toBe("Fairy ring blr");
  });
});

describe("replaceTemplates", () => {
  it("replaces whole templates even with nested ones inside", () => {
    expect(
      replaceTemplates("a {{Needed|{{SCP|Agility|50}}|skills=x}} b", "Needed", () => "N"),
    ).toBe("a N b");
  });
});
