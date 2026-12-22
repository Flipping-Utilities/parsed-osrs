// Tests for the publish gate in scripts/check-data.mjs (plain node, so it can
// run in the cron image without a build). Kept under src/ so the default
// vitest include picks it up.
import {
  buildManifest,
  checkData,
  checkShrink,
  distinctCount,
  fileEntry,
  isTmpFile,
  keyFilesFor,
  parseNulList,
  splitList,
} from "../../scripts/check-data.mjs";

type Tree = Record<string, string>;

function fakeRepo(head: Tree, work: Tree) {
  const changed = new Set<string>();
  for (const p of new Set([...Object.keys(head), ...Object.keys(work)])) {
    if (head[p] !== work[p]) changed.add(p);
  }
  return {
    games: ["osrs", "rs3"],
    git: {
      changedPaths: () => [...changed],
      headHas: (rel: string) => rel in head,
      headContent: (rel: string) => head[rel],
    },
    readFile: (rel: string) => Buffer.from(work[rel]),
    exists: (rel: string) => rel in work,
  };
}

const items = (n: number) => JSON.stringify(Array.from({ length: n }, (_, id) => ({ id })));

describe("check-data helpers", () => {
  it("splits game lists on spaces and commas", () => {
    expect(splitList(" osrs  rs3,hc ")).toEqual(["osrs", "rs3", "hc"]);
    expect(splitList(undefined)).toEqual([]);
  });

  it("maps games to their key files", () => {
    const files = keyFilesFor(["osrs", "rs3", "nope"]);
    expect(files).toContain("data/items/all-items.json");
    expect(files).toContain("data/rs3/items/all-items.json");
    expect(files).toContain("data/monsters/all-monsters.json");
    expect(files.every((f: string) => f.startsWith("data/"))).toBe(true);
  });

  it("parses NUL-separated git output", () => {
    expect(parseNulList('data/a.json\0data/modules/"odd" name.json\0')).toEqual([
      "data/a.json",
      'data/modules/"odd" name.json',
    ]);
  });

  it("recognises temp files from interrupted atomic writes", () => {
    expect(isTmpFile("data/items/all-items.json.tmp-123-0")).toBe(true);
    expect(isTmpFile("data/items/all-items.json")).toBe(false);
  });

  it("allows small drops and rejects drops over 5%", () => {
    expect(checkShrink("f", 1000, 951)).toBeNull();
    expect(checkShrink("f", 1000, 950)).toBeNull();
    expect(checkShrink("f", 1000, 949)).toMatch(/1000 -> 949/);
    expect(checkShrink("f", 1000, 0)).toMatch(/-100\.0%/);
    // Tiny lists can lose a couple of records without tripping the gate.
    expect(checkShrink("f", 10, 8)).toBeNull();
    expect(checkShrink("f", 10, 7)).not.toBeNull();
    // New files and growth always pass.
    expect(checkShrink("f", null, 3)).toBeNull();
    expect(checkShrink("f", 10, 50)).toBeNull();
  });

  it("describes a file by count, size and hash", () => {
    expect(fileEntry(Buffer.from("[]"), 0)).toEqual({
      count: 0,
      bytes: 2,
      sha256: "4f53cda18c2baa0c0354bb5f9a3ecbe5ed12ab4d8e11ba873c2f11161202b945",
    });
  });

  it("builds a manifest with sorted files and provenance", () => {
    const m = buildManifest({
      generatedAt: "2026-12-21T06:00:00.000Z",
      gitSha: "",
      imageTag: undefined,
      games: ["osrs", "rs3"],
      failed: ["rs3"],
      files: { "data/b.json": { bytes: 1 }, "data/a.json": { bytes: 2 } },
    });
    expect(m).toMatchObject({
      schemaVersion: 1,
      scraper: { gitSha: "unknown", imageTag: null },
      failed: ["rs3"],
    });
    expect(Object.keys(m.files)).toEqual(["data/a.json", "data/b.json"]);
  });
});

describe("checkData", () => {
  it("passes a healthy update and lists key files", () => {
    const repo = fakeRepo(
      { "data/items/all-items.json": items(100), "data/templates/x.json": "{}" },
      { "data/items/all-items.json": items(101), "data/templates/x.json": '{"a":1}' },
    );
    const { errors, files } = checkData(repo);
    expect(errors).toEqual([]);
    expect(files["data/items/all-items.json"]).toMatchObject({ count: 101 });
  });

  it("rejects truncated JSON in any changed file", () => {
    const repo = fakeRepo(
      { "data/templates/x.json": "{}" },
      { "data/templates/x.json": '{"a":', "data/modules/y.json.lua": "not json" },
    );
    const { errors } = checkData(repo);
    expect(errors).toHaveLength(1);
    expect(errors[0]).toMatch(/data\/templates\/x\.json: invalid JSON/);
  });

  it("rejects a key file that shrank by more than 5%", () => {
    const repo = fakeRepo(
      { "data/rs3/items/all-items.json": items(1000) },
      { "data/rs3/items/all-items.json": items(900) },
    );
    expect(checkData(repo).errors).toEqual([
      expect.stringMatching(/data\/rs3\/items\/all-items\.json: record count dropped 1000 -> 900/),
    ]);
  });

  it("counts exact duplicate records once, so a dedupe passes", () => {
    const dupes = JSON.stringify([
      ...Array.from({ length: 900 }, (_, id) => ({ id })),
      ...Array.from({ length: 100 }, () => ({ id: 1 })),
    ]);
    const repo = fakeRepo(
      { "data/rs3/monsters/all-monsters.json": dupes },
      { "data/rs3/monsters/all-monsters.json": items(900) },
    );
    const { errors, files } = checkData(repo);
    expect(errors).toEqual([]);
    expect(files["data/rs3/monsters/all-monsters.json"]).toMatchObject({ count: 900 });
    expect(distinctCount([{ a: 1 }, { a: 1 }, { a: 2 }])).toBe(2);
  });

  it("rejects a key file that was deleted or is no longer an array", () => {
    const repo = fakeRepo(
      { "data/items/all-items.json": items(10), "data/npcs/all-npcs.json": items(10) },
      { "data/npcs/all-npcs.json": "{}" },
    );
    const { errors } = checkData(repo);
    expect(errors).toContain("data/items/all-items.json: missing (present in HEAD)");
    expect(errors).toContain("data/npcs/all-npcs.json: expected a JSON array");
  });

  it("rejects leftover temp files", () => {
    const repo = fakeRepo({}, { "data/items/all-items.json.tmp-42-0": "[" });
    expect(checkData(repo).errors).toEqual([
      "data/items/all-items.json.tmp-42-0: leftover temp file from an interrupted write",
    ]);
  });

  it("ignores the manifest itself", () => {
    const repo = fakeRepo({}, { "data/manifest.json": "garbage" });
    expect(checkData(repo).errors).toEqual([]);
  });
});
