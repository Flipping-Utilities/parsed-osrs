import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { createTempDb, type TempDb } from "../../../test/temp-db";
import { PageTags } from "../../constants/tags";
import { rebuildAliases, PageListDumper } from "./page-list.dumper";
import type { DatabaseService } from "../database/database.service";
import type { RedirectPair, WikiRequestService } from "../wiki/wikiRequest.service";

const pair = (from: string, toPageId: number) => ({ from, toPageId });

describe("rebuildAliases", () => {
  it("attaches each redirect to the page it targets", () => {
    const result = rebuildAliases(
      [
        { id: 1, aliases: [] },
        { id: 2, aliases: [] },
      ],
      [pair("Alias A", 1), pair("Alias B", 2), pair("Alias C", 2)],
    );
    expect(result).toEqual([
      { id: 1, aliases: ["Alias A"] },
      { id: 2, aliases: ["Alias B", "Alias C"] },
    ]);
  });

  it("drops aliases whose redirect no longer exists (rebuilt from scratch)", () => {
    const result = rebuildAliases(
      [{ id: 1, aliases: ["Kept", "Deleted redirect"] }],
      [pair("Kept", 1)],
    );
    expect(result).toEqual([{ id: 1, aliases: ["Kept"] }]);
  });

  it("clears the aliases of a page no redirect points at anymore", () => {
    expect(rebuildAliases([{ id: 1, aliases: ["Old"] }], [])).toEqual([{ id: 1, aliases: [] }]);
  });

  it("keeps the stored order of still-valid aliases and appends new ones", () => {
    const result = rebuildAliases(
      [{ id: 1, aliases: ["B", "A"] }],
      [pair("A", 1), pair("New", 1), pair("B", 1)],
    );
    expect(result).toEqual([{ id: 1, aliases: ["B", "A", "New"] }]);
  });

  it("omits pages whose aliases are unchanged (delta skip)", () => {
    expect(rebuildAliases([{ id: 1, aliases: ["A", "B"] }], [pair("B", 1), pair("A", 1)])).toEqual(
      [],
    );
  });

  it("treats null aliases as empty and ignores pairs for unknown pages", () => {
    expect(rebuildAliases([{ id: 1, aliases: null }], [pair("X", 999)])).toEqual([]);
    expect(rebuildAliases([{ id: 1, aliases: null }], [pair("X", 1)])).toEqual([
      { id: 1, aliases: ["X"] },
    ]);
  });

  it("dedupes repeated pairs and does not mutate its input", () => {
    const pages = [{ id: 1, aliases: ["Original"] }];
    const result = rebuildAliases(pages, [pair("Original", 1), pair("Added", 1), pair("Added", 1)]);
    expect(result).toEqual([{ id: 1, aliases: ["Original", "Added"] }]);
    expect(pages[0].aliases).toEqual(["Original"]);
  });
});

function makeWiki() {
  return {
    queryAllPagesPromise: vi.fn(),
    queryRedirectPairs: vi.fn(async (_ns: number): Promise<RedirectPair[]> => []),
  };
}

function makeDumper(tmp: TempDb, wiki: ReturnType<typeof makeWiki>) {
  return new PageListDumper(
    wiki as unknown as WikiRequestService,
    tmp.service as unknown as DatabaseService,
  );
}

const slim = (id: number) => ({ pageid: id, title: `Page ${id}`, ns: 0 });

describe("PageListDumper with a real DB", () => {
  let tmp: TempDb;
  let wiki: ReturnType<typeof makeWiki>;

  beforeEach(async () => {
    tmp = await createTempDb();
    wiki = makeWiki();
  });

  afterEach(() => tmp.cleanup());

  describe("dumpRedirectList", () => {
    it("sweeps every tracked namespace and rebuilds aliases", async () => {
      await tmp.insertPages([
        { id: 1, title: "Abyssal whip", namespace: 0, aliases: ["Whip", "Stale"] },
        { id: 2, title: "Update:Foo", namespace: 112, aliases: [] },
        { id: 3, title: "Bones", namespace: 0, aliases: [] },
      ]);
      wiki.queryRedirectPairs.mockImplementation(async (ns: number) =>
        ns === 0
          ? [
              { from: "Whip", to: "Abyssal whip", toPageId: 1 },
              { from: "Abby whip", to: "Abyssal whip", toPageId: 1 },
              { from: "Untracked", to: "Something", toPageId: 999 },
            ]
          : [{ from: "Update:Foo (old)", to: "Update:Foo", toPageId: 2 }],
      );

      await makeDumper(tmp, wiki).dumpRedirectList();

      expect(wiki.queryRedirectPairs.mock.calls.map((c) => c[0])).toEqual([0, 112]);
      const aliases = Object.fromEntries((await tmp.pages()).map((p) => [p.id, p.aliases]));
      expect(aliases).toEqual({ 1: ["Whip", "Abby whip"], 2: ["Update:Foo (old)"], 3: [] });
    });

    it("writes nothing when the sweep returns no redirects", async () => {
      await tmp.insertPages([{ id: 1, title: "A", namespace: 0, aliases: ["Kept"] }]);

      await makeDumper(tmp, wiki).dumpRedirectList();

      expect((await tmp.pages())[0].aliases).toEqual(["Kept"]);
    });

    it("writes nothing when the sweep finds far fewer aliases than are stored", async () => {
      await tmp.insertPages([
        { id: 1, title: "A", namespace: 0, aliases: ["a1", "a2", "a3", "a4"] },
        { id: 2, title: "B", namespace: 0, aliases: ["b1", "b2", "b3", "b4"] },
      ]);
      wiki.queryRedirectPairs.mockResolvedValue([{ from: "a1", to: "A", toPageId: 1 }]);

      await makeDumper(tmp, wiki).dumpRedirectList();

      const pages = await tmp.pages();
      expect(pages.map((p) => p.aliases?.length)).toEqual([4, 4]);
    });

    it("issues no requests for an empty DB", async () => {
      await makeDumper(tmp, wiki).dumpRedirectList();
      expect(wiki.queryRedirectPairs).not.toHaveBeenCalled();
    });
  });

  describe("tag lists (registerAndTagPages)", () => {
    it("registers pages and tags them", async () => {
      wiki.queryAllPagesPromise.mockResolvedValue([1, 2, 3].map(slim));

      await makeDumper(tmp, wiki).dumpShopPageList();

      expect(await tmp.taggedIds(PageTags.SHOP)).toEqual([1, 2, 3]);
      expect((await tmp.pages()).map((p) => p.title)).toEqual(["Page 1", "Page 2", "Page 3"]);
    });

    it("removes the tag from pages no longer in the list and marks them dirty", async () => {
      const ids = Array.from({ length: 10 }, (_, i) => i + 1);
      await tmp.insertPages(
        ids.map((id) => ({
          id,
          title: `Page ${id}`,
          namespace: 0,
          text: "x",
          revisionId: 5,
          fullfetchRevisionId: 5,
        })),
      );
      await tmp.tag(ids, PageTags.SHOP);
      await tmp.tag([10], PageTags.NPC);
      wiki.queryAllPagesPromise.mockResolvedValue(ids.slice(0, 9).map(slim));

      await makeDumper(tmp, wiki).dumpShopPageList();

      expect(await tmp.taggedIds(PageTags.SHOP)).toEqual(ids.slice(0, 9));
      // Other tags on the same page are untouched.
      expect(await tmp.taggedIds(PageTags.NPC)).toEqual([10]);
      const page10 = (await tmp.pages()).find((p) => p.id === 10)!;
      expect(page10.fullfetchRevisionId).toBeNull();
      const page1 = (await tmp.pages()).find((p) => p.id === 1)!;
      expect(page1.fullfetchRevisionId).toBe(5);
    });

    it("does not prune when the new list is much smaller than the tagged set", async () => {
      const ids = Array.from({ length: 10 }, (_, i) => i + 1);
      await tmp.insertPages(ids.map((id) => ({ id, title: `Page ${id}`, namespace: 0 })));
      await tmp.tag(ids, PageTags.SHOP);
      wiki.queryAllPagesPromise.mockResolvedValue(ids.slice(0, 7).map(slim));

      await makeDumper(tmp, wiki).dumpShopPageList();

      expect(await tmp.taggedIds(PageTags.SHOP)).toEqual(ids);
    });

    it("keeps every tag when the list comes back empty", async () => {
      await tmp.insertPages([{ id: 1, title: "Page 1", namespace: 0 }]);
      await tmp.tag([1], PageTags.SHOP);
      wiki.queryAllPagesPromise.mockResolvedValue([]);

      await makeDumper(tmp, wiki).dumpShopPageList();

      expect(await tmp.taggedIds(PageTags.SHOP)).toEqual([1]);
    });

    it("registers news pages in the game's news namespace", async () => {
      wiki.queryAllPagesPromise.mockResolvedValue([{ pageid: 7, title: "Update:Hi", ns: 112 }]);
      const dumper = makeDumper(tmp, wiki);
      // Don't write the page-list JSON into the working tree.
      vi.spyOn(
        dumper as unknown as { saveFile: () => Promise<void> },
        "saveFile",
      ).mockResolvedValue();

      await dumper.dumpNewsPageList();

      expect(wiki.queryAllPagesPromise.mock.calls[0][1]).toMatchObject({ apnamespace: "112" });
      expect((await tmp.pages())[0].namespace).toBe(112);
      expect(await tmp.taggedIds(PageTags.NEWS)).toEqual([7]);
    });
  });
});

describe("PageListDumper.dumpAllPagesPageList", () => {
  let tmp: TempDb;
  let wiki: ReturnType<typeof makeWiki>;

  beforeEach(async () => {
    tmp = await createTempDb();
    wiki = makeWiki();
  });

  afterEach(() => tmp.cleanup());

  it("lists mainspace non-redirect articles and registers them untagged", async () => {
    await tmp.insertPages([{ id: 1, title: "Page 1", namespace: 0 }]);
    await tmp.tag([1], PageTags.ITEM);
    wiki.queryAllPagesPromise.mockResolvedValue(
      Array.from({ length: 300 }, (_, i) => slim(i + 1)),
    );

    await makeDumper(tmp, wiki).dumpAllPagesPageList();

    expect(wiki.queryAllPagesPromise).toHaveBeenCalledWith(
      "allpages",
      expect.objectContaining({
        list: "allpages",
        apnamespace: "0",
        apfilterredir: "nonredirects",
      }),
    );
    const pages = await tmp.pages();
    expect(pages).toHaveLength(300);
    expect(pages.every((p) => p.namespace === 0)).toBe(true);
    // Existing tags are untouched; the new rows carry none.
    expect(await tmp.taggedIds(PageTags.ITEM)).toEqual([1]);
  });
});
