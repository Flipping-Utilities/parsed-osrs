import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from "fs";
import path from "path";
import { beforeEach, afterEach, describe, expect, it, vi } from "vitest";

// vi.mock factories are hoisted above all top-level statements, so any value
// they close over must itself be hoisted. We can't use the `path` import
// inside the hoisted callback (it hasn't been initialized yet), so plain
// string concatenation it is.
const { TEST_DIR, TEST_MODULES_FOLDER } = vi.hoisted(() => {
  // __dirname here points at src/modules/dumpers/. Go up three segments to
  // the package root, then into test/.tmp-module-dumper/modules.
  const root = __dirname.split(/[\\/]/).slice(0, -3).join("/");
  const testDir = `${root}/test/.tmp-module-dumper`;
  return {
    TEST_DIR: testDir,
    TEST_MODULES_FOLDER: `${testDir}/modules`,
  };
});

// Mock MODULES_FOLDER before module.dumper.ts is imported. Only MODULES_FOLDER
// is exposed because that is the only path symbol this dumper (and therefore
// this test) cares about; loading the real paths.ts would eagerly mkdir a pile
// of dev folders under the cwd.
vi.mock("../../constants/paths", () => ({
  MODULES_FOLDER: TEST_MODULES_FOLDER,
}));

import { isExcludedModule, ModuleDumper, sanitizeModuleFilename } from "./module.dumper";
import type {
  ModulePageInfo,
  PagesByIdsResult,
  WikiPageWithContent,
  WikiRequestService,
} from "../wiki/wikiRequest.service";

function makePage(opts: {
  pageid: number;
  title: string;
  revid?: number;
  content?: string;
}): WikiPageWithContent {
  const title = opts.title;
  return {
    pageid: opts.pageid,
    pagename: title,
    title,
    displaytitle: title,
    revid: opts.revid ?? 1,
    rawContent: opts.content ?? "",
    content: "",
  };
}

interface FakeModule {
  pageid: number;
  title: string;
  revid: number;
  content: string;
}

/**
 * A fake wiki: `queryModulePages` lists `modules` (with their revid, no
 * content) and `queryPagesByIds` serves content for the requested ids.
 * Ids not in `modules` come back as missing.
 */
function makeFakeWiki(initial: FakeModule[] = []) {
  let modules = initial;
  const wiki = {
    queryModulePages: vi.fn(
      async (): Promise<ModulePageInfo[]> =>
        modules.map((m) => ({ pageid: m.pageid, title: m.title, lastrevid: m.revid })),
    ),
    queryPagesByIds: vi.fn(async (ids: number[]): Promise<PagesByIdsResult> => {
      const byId = new Map(modules.map((m) => [m.pageid, m]));
      return {
        pages: ids
          .filter((id) => byId.has(id))
          .map((id) => {
            const m = byId.get(id)!;
            return makePage({
              pageid: m.pageid,
              title: m.title,
              revid: m.revid,
              content: m.content,
            });
          }),
        missing: ids.filter((id) => !byId.has(id)),
        failed: [],
      };
    }),
    getRawText: vi.fn(),
  };
  return {
    wiki,
    setModules: (next: FakeModule[]) => {
      modules = next;
    },
    dumper: () => new ModuleDumper(wiki as unknown as WikiRequestService),
  };
}

const read = (name: string) => readFileSync(path.join(TEST_MODULES_FOLDER, name), "utf8");
const visibleFiles = () =>
  readdirSync(TEST_MODULES_FOLDER)
    .filter((f) => !f.startsWith("."))
    .sort();

describe("ModuleDumper", () => {
  beforeEach(() => {
    rmSync(TEST_DIR, { recursive: true, force: true });
    mkdirSync(TEST_MODULES_FOLDER, { recursive: true });
  });

  afterEach(() => {
    rmSync(TEST_DIR, { recursive: true, force: true });
  });

  describe("dumpAllModules — output files", () => {
    it("writes each module as a flat .lua file", async () => {
      const fake = makeFakeWiki([
        { pageid: 1, title: "Module:Foo", revid: 1, content: "foo-source" },
        { pageid: 2, title: "Module:Bar/sub", revid: 1, content: "bar-sub-source" },
        { pageid: 3, title: "Module:GELimits/data.json", revid: 1, content: "return { ... }" },
        { pageid: 4, title: "Module:Has Space", revid: 1, content: "with-space" },
      ]);

      await fake.dumper().dumpAllModules();

      expect(read("Foo.lua")).toBe("foo-source");
      expect(read("Bar__sub.lua")).toBe("bar-sub-source");
      expect(read("GELimits__data.json.lua")).toBe("return { ... }");
      expect(read("Has Space.lua")).toBe("with-space");
    });

    it("skips modules whose fetched source is empty", async () => {
      const fake = makeFakeWiki([
        { pageid: 1, title: "Module:HasContent", revid: 1, content: "real source" },
        { pageid: 2, title: "Module:Empty", revid: 1, content: "" },
      ]);

      await fake.dumper().dumpAllModules();

      expect(visibleFiles()).toEqual(["HasContent.lua"]);
    });

    it("preserves the subpage naming convention (slashes → __)", async () => {
      const fake = makeFakeWiki([
        { pageid: 1, title: "Module:Deep/nested/page", revid: 1, content: "deep" },
      ]);

      await fake.dumper().dumpAllModules();

      expect(read("Deep__nested__page.lua")).toBe("deep");
    });
  });

  describe("dumpAllModules — batching", () => {
    it("lists once and fetches content in batches of at most 50, never via getRawText", async () => {
      const fake = makeFakeWiki(
        Array.from({ length: 110 }, (_, i) => ({
          pageid: 1000 + i,
          title: `Module:Test${i}`,
          revid: 1,
          // Empty sources: nothing is written, which keeps this test fast.
          content: "",
        })),
      );

      await fake.dumper().dumpAllModules();

      expect(fake.wiki.queryModulePages).toHaveBeenCalledTimes(1);
      expect(fake.wiki.getRawText).not.toHaveBeenCalled();
      expect(fake.wiki.queryPagesByIds).toHaveBeenCalledTimes(3);
      for (const call of fake.wiki.queryPagesByIds.mock.calls) {
        expect(call[0].length).toBeLessThanOrEqual(50);
      }
    });

    it("leaves the folder untouched when the listing is empty", async () => {
      writeFileSync(path.join(TEST_MODULES_FOLDER, "Existing.lua"), "keep me");
      const fake = makeFakeWiki([]);

      const stats = await fake.dumper().dumpAllModules();

      expect(fake.wiki.queryPagesByIds).not.toHaveBeenCalled();
      expect(stats.pruned).toBe(0);
      expect(read("Existing.lua")).toBe("keep me");
    });
  });

  describe("dumpAllModules — revid gating", () => {
    it("fetches only modules whose listed revid differs from the index", async () => {
      const fake = makeFakeWiki([
        { pageid: 1, title: "Module:Stable", revid: 100, content: "stable-v1" },
        { pageid: 2, title: "Module:Changed", revid: 200, content: "changed-v1" },
      ]);
      await fake.dumper().dumpAllModules();

      fake.setModules([
        { pageid: 1, title: "Module:Stable", revid: 100, content: "stable-v1" },
        { pageid: 2, title: "Module:Changed", revid: 201, content: "changed-v2" },
      ]);
      fake.wiki.queryPagesByIds.mockClear();
      await fake.dumper().dumpAllModules();

      expect(fake.wiki.queryPagesByIds).toHaveBeenCalledTimes(1);
      expect(fake.wiki.queryPagesByIds.mock.calls[0][0]).toEqual([2]);
      expect(read("Changed.lua")).toBe("changed-v2");
    });

    it("does not fetch anything when nothing changed (index persists across instances)", async () => {
      const fake = makeFakeWiki([{ pageid: 1, title: "Module:Persist", revid: 42, content: "v" }]);
      await fake.dumper().dumpAllModules();
      writeFileSync(path.join(TEST_MODULES_FOLDER, "Persist.lua"), "PRE-RUN-VALUE");

      fake.wiki.queryPagesByIds.mockClear();
      await fake.dumper().dumpAllModules();

      expect(fake.wiki.queryPagesByIds).not.toHaveBeenCalled();
      expect(read("Persist.lua")).toBe("PRE-RUN-VALUE");
    });

    it("re-fetches a module whose revid is unchanged but whose file is missing", async () => {
      const fake = makeFakeWiki([{ pageid: 1, title: "Module:Gone", revid: 7, content: "src" }]);
      await fake.dumper().dumpAllModules();
      rmSync(path.join(TEST_MODULES_FOLDER, "Gone.lua"));

      fake.wiki.queryPagesByIds.mockClear();
      await fake.dumper().dumpAllModules();

      expect(fake.wiki.queryPagesByIds).toHaveBeenCalledWith([1]);
      expect(read("Gone.lua")).toBe("src");
    });

    it("re-writes a module whose revid changes back to a previously-seen value", async () => {
      const fake = makeFakeWiki([{ pageid: 1, title: "Module:Revert", revid: 50, content: "a" }]);
      await fake.dumper().dumpAllModules();
      fake.setModules([{ pageid: 1, title: "Module:Revert", revid: 51, content: "b" }]);
      await fake.dumper().dumpAllModules();
      fake.setModules([{ pageid: 1, title: "Module:Revert", revid: 50, content: "restored" }]);
      await fake.dumper().dumpAllModules();

      expect(read("Revert.lua")).toBe("restored");
    });
  });

  describe("dumpAllModules — exclusions", () => {
    it("never fetches sandbox, user and price-data modules and prunes their old files", async () => {
      writeFileSync(path.join(TEST_MODULES_FOLDER, "GEPrices__data.json.lua"), "old prices");
      writeFileSync(path.join(TEST_MODULES_FOLDER, "Sandbox__User_Foo.lua"), "old sandbox");
      const fake = makeFakeWiki([
        { pageid: 1, title: "Module:GELimits/data.json", revid: 1, content: "limits" },
        { pageid: 2, title: "Module:GEPrices/data.json", revid: 1, content: "prices" },
        { pageid: 3, title: "Module:GEVolumesHCW/data.json", revid: 1, content: "volumes" },
        { pageid: 4, title: "Module:LastPricesFSW/data", revid: 1, content: "last" },
        { pageid: 5, title: "Module:GEPricesByIDs/data.json", revid: 1, content: "byids" },
        { pageid: 6, title: "Module:Sandbox/User:Foo", revid: 1, content: "sandbox" },
        { pageid: 7, title: "Module:Calc/User:Bar", revid: 1, content: "user calc" },
        { pageid: 8, title: "Module:Infobox/sandbox", revid: 1, content: "infobox sandbox" },
      ]);

      const stats = await fake.dumper().dumpAllModules();

      const fetchedIds = fake.wiki.queryPagesByIds.mock.calls.flatMap((c) => c[0]);
      expect(fetchedIds.sort()).toEqual([1, 8]);
      expect(visibleFiles()).toEqual(["GELimits__data.json.lua", "Infobox__sandbox.lua"]);
      expect(stats.excluded).toBe(6);
      const index = JSON.parse(read(".module-index.json"));
      expect(Object.keys(index).sort()).toEqual([
        "Module:GELimits/data.json",
        "Module:Infobox/sandbox",
      ]);
    });
  });

  describe("dumpAllModules — stale-file pruning", () => {
    it("deletes files no current module produces (old naming, deleted modules)", async () => {
      writeFileSync(path.join(TEST_MODULES_FOLDER, "Foo"), "old naming without .lua");
      writeFileSync(path.join(TEST_MODULES_FOLDER, "Deleted.lua"), "deleted module");
      mkdirSync(path.join(TEST_MODULES_FOLDER, "some-dir"));
      const fake = makeFakeWiki([{ pageid: 1, title: "Module:Foo", revid: 1, content: "foo" }]);

      const stats = await fake.dumper().dumpAllModules();

      expect(stats.pruned).toBe(2);
      expect(visibleFiles()).toEqual(["Foo.lua", "some-dir"]);
      expect(existsSync(path.join(TEST_MODULES_FOLDER, ".module-index.json"))).toBe(true);
    });

    it("drops a module deleted on the wiki from the folder and the index", async () => {
      const alive = Array.from({ length: 5 }, (_, i) => ({
        pageid: i + 1,
        title: `Module:Alive${i}`,
        revid: 1,
        content: "alive",
      }));
      const fake = makeFakeWiki([
        ...alive,
        { pageid: 99, title: "Module:Doomed", revid: 1, content: "doomed" },
      ]);
      await fake.dumper().dumpAllModules();
      fake.setModules(alive);
      await fake.dumper().dumpAllModules();

      expect(visibleFiles()).not.toContain("Doomed.lua");
      expect(visibleFiles()).toHaveLength(5);
      expect(Object.keys(JSON.parse(read(".module-index.json")))).not.toContain("Module:Doomed");
    });

    it("does not prune when the listing is much smaller than the previous index", async () => {
      const many = Array.from({ length: 10 }, (_, i) => ({
        pageid: i + 1,
        title: `Module:M${i}`,
        revid: 1,
        content: `m${i}`,
      }));
      const fake = makeFakeWiki(many);
      await fake.dumper().dumpAllModules();

      // A truncated listing (3 of 10) must not wipe the other 7 files.
      fake.setModules(many.slice(0, 3));
      const stats = await fake.dumper().dumpAllModules();

      expect(stats.pruned).toBe(0);
      expect(visibleFiles()).toHaveLength(10);
      expect(Object.keys(JSON.parse(read(".module-index.json")))).toHaveLength(10);
    });
  });

  describe("dumpAllModules — crash resistance", () => {
    it("continues dumping after a write failure instead of aborting the batch", async () => {
      const fake = makeFakeWiki([
        { pageid: 1, title: "Module:Good", revid: 1, content: "good-1" },
        { pageid: 2, title: "Module:Bad", revid: 1, content: "bad" },
        { pageid: 3, title: "Module:AlsoGood", revid: 1, content: "good-3" },
      ]);

      // Pre-create `Bad.lua` as a directory so writeFileSync('...Bad.lua', source)
      // fails with EISDIR — a natural write failure on every OS.
      mkdirSync(path.join(TEST_MODULES_FOLDER, "Bad.lua"));

      // Must NOT throw — the failure is caught and the dump continues.
      const stats = await fake.dumper().dumpAllModules();

      expect(stats.failed).toBe(1);
      expect(read("Good.lua")).toBe("good-1");
      expect(read("AlsoGood.lua")).toBe("good-3");
    });
  });
});

describe("isExcludedModule", () => {
  it.each([
    "Module:Sandbox",
    "Module:Sandbox/Map",
    "Module:Sandbox/User:Admblack/Test",
    "Module:Module:Sandbox/User:Spoiledduc/Skill calc/AgilityBarb",
    "Module:User:Crocs/Collection log/Data",
    "Module:Recipe/User:FastFink",
    "Module:GEPrices/data.json",
    "Module:GEPrices/data.json/doc",
    "Module:GEPricesByIDs/data.json",
    "Module:GEVolumesFSW/data",
    "Module:LastPricesHCW/data.json",
  ])("excludes %s", (title) => {
    expect(isExcludedModule(title)).toBe(true);
  });

  it.each([
    "Module:GELimits/data.json",
    "Module:Exchange/Citizen trousers",
    "Module:Infobox Item/sandbox",
    "Module:User hiscores",
    "Module:Addcommas",
  ])("keeps %s", (title) => {
    expect(isExcludedModule(title)).toBe(false);
  });
});

describe("sanitizeModuleFilename", () => {
  it("strips the Module: namespace prefix and appends .lua", () => {
    expect(sanitizeModuleFilename("Module:Foo")).toBe("Foo.lua");
  });

  it("replaces forward slashes with __ (subpage flattening)", () => {
    expect(sanitizeModuleFilename("Module:Foo/Bar/Baz")).toBe("Foo__Bar__Baz.lua");
  });

  it("replaces colons with _ (Windows-reserved)", () => {
    expect(sanitizeModuleFilename("Module:User:Spoiledduc")).toBe("User_Spoiledduc.lua");
  });

  it("handles the exact title from the production crash", () => {
    // This title produced an ENOENT on Windows because the sanitized name
    // still contained `:` characters from the User: namespace.
    const title = "Module:Sandbox/User:Spoiledduc/Skill calc/AgilityBarb";
    const result = sanitizeModuleFilename(title);
    // No reserved characters should remain (other than the `.lua` extension).
    expect(result).not.toMatch(/[:<>"|?*]/);
    expect(result).toBe("Sandbox__User_Spoiledduc__Skill calc__AgilityBarb.lua");
  });

  it("handles a title with a double Module: prefix", () => {
    // Module:Module:Sandbox → strip first prefix → Module:Sandbox → : → _
    expect(sanitizeModuleFilename("Module:Module:Sandbox")).toBe("Module_Sandbox.lua");
  });

  it("replaces all Windows-reserved characters", () => {
    const title = 'Module:A<B>C"D|E?F*G';
    const result = sanitizeModuleFilename(title);
    expect(result).toBe("A_B_C_D_E_F_G.lua");
  });

  it("replaces backslashes with __", () => {
    expect(sanitizeModuleFilename("Module:Foo\\Bar")).toBe("Foo__Bar.lua");
  });

  it("removes ../ traversal sequences", () => {
    // The `../` sequence is stripped first, then remaining `/` → `__`.
    expect(sanitizeModuleFilename("Module:../etc/passwd")).toBe("etc__passwd.lua");
    expect(sanitizeModuleFilename("Module:../etc/../passwd")).toBe("etc__passwd.lua");
  });

  it("preserves spaces and dots", () => {
    expect(sanitizeModuleFilename("Module:GELimits/data.json")).toBe("GELimits__data.json.lua");
    expect(sanitizeModuleFilename("Module:Has Space")).toBe("Has Space.lua");
  });

  it("strips trailing dots and whitespace before appending .lua (Win32-API normalisation)", () => {
    // Module:Exchange/Premade blurb' sp. — the trailing `.` was preserved by
    // Node's fs but invisible to git/cmd/Explorer, so `git add` failed with
    // `No such file or directory`. Internal dots and spaces are kept. The
    // `.lua` extension is appended AFTER the trailing-strip so we don't end
    // up with `Foo..lua`.
    expect(sanitizeModuleFilename("Module:Exchange/Premade blurb' sp.")).toBe(
      "Exchange__Premade blurb' sp.lua",
    );
    expect(sanitizeModuleFilename("Module:trailing space ")).toBe("trailing space.lua");
    expect(sanitizeModuleFilename("Module:many dots...")).toBe("many dots.lua");
    expect(sanitizeModuleFilename("Module:mixed . . .")).toBe("mixed.lua");
  });
});
