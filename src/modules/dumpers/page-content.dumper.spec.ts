import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { createTempDb, type TempDb } from "../../../test/temp-db";
import { PageTags } from "../../constants/tags";
import type { DatabaseService } from "../database/database.service";
import type { PagesByIdsResult, WikiRequestService } from "../wiki/wikiRequest.service";
import { PageContentDumper } from "./page-content.dumper";
import { RECENT_CHANGES_OVERLAP_MS } from "./refresh-changed-pages";

/**
 * Fake wiki: `latest` maps page id → [revid, content]; ids not in it are
 * missing, ids in `unreachable` never come back.
 */
function makeWiki(latest: Map<number, [number, string]>, unreachable = new Set<number>()) {
  return {
    queryPagesByIds: vi.fn(
      async (ids: number[]): Promise<PagesByIdsResult> => ({
        pages: ids
          .filter((id) => latest.has(id) && !unreachable.has(id))
          .map((id) => {
            const [revid, text] = latest.get(id)!;
            return {
              pageid: id,
              pagename: `P${id}`,
              title: `P${id}`,
              displaytitle: `P${id}`,
              revid,
              content: "",
              rawContent: text,
            };
          }),
        missing: ids.filter((id) => !latest.has(id)),
        failed: ids.filter((id) => latest.has(id) && unreachable.has(id)),
      }),
    ),
    queryChangedPagesSince: vi.fn(async (): Promise<Map<number, number>> => new Map()),
  };
}

function makeDumper(tmp: TempDb, wiki: ReturnType<typeof makeWiki>) {
  return new PageContentDumper(
    wiki as unknown as WikiRequestService,
    tmp.service as unknown as DatabaseService,
  );
}

const row = (id: number, revisionId: number | null, full: number | null, text: string | null) => ({
  id,
  title: `P${id}`,
  namespace: 0,
  revisionId,
  fullfetchRevisionId: full,
  text,
});

describe("PageContentDumper with a real DB", () => {
  let tmp: TempDb;

  beforeEach(async () => {
    tmp = await createTempDb();
  });

  afterEach(() => tmp.cleanup());

  describe("dumpDirtyPages", () => {
    it("re-fetches rows with a NULL or stale full_revision_id, and only those", async () => {
      await tmp.insertPages([
        row(1, 10, 10, "clean"),
        row(2, 11, 10, "bumped by recentchanges"),
        row(3, 10, null, "invalidated by a full refresh"),
        row(4, null, null, null), // never fetched: dumpPagesWithMissingContent's job
      ]);
      const wiki = makeWiki(
        new Map([
          [1, [10, "clean"]],
          [2, [11, "new 2"]],
          [3, [12, "new 3"]],
          [4, [1, "new 4"]],
        ]),
      );

      const result = await makeDumper(tmp, wiki).dumpDirtyPages();

      expect(wiki.queryPagesByIds).toHaveBeenCalledTimes(1);
      expect(wiki.queryPagesByIds.mock.calls[0][0].sort()).toEqual([2, 3]);
      expect(result.fetched.map((p) => p.pageid).sort()).toEqual([2, 3]);
      const pages = await tmp.pages();
      expect(pages.map((p) => [p.id, p.revisionId, p.fullfetchRevisionId, p.text])).toEqual([
        [1, 10, 10, "clean"],
        [2, 11, 11, "new 2"],
        [3, 12, 12, "new 3"],
        [4, null, null, null],
      ]);
    });

    it("leaves pages that could not be fetched dirty for the next run", async () => {
      await tmp.insertPages([row(1, 11, 10, "old")]);
      const wiki = makeWiki(new Map([[1, [11, "new"]]]), new Set([1]));

      const result = await makeDumper(tmp, wiki).dumpDirtyPages();

      expect(result.failed).toEqual([1]);
      const [page] = await tmp.pages();
      expect([page.revisionId, page.fullfetchRevisionId, page.text]).toEqual([11, 10, "old"]);
    });
  });

  describe("missing pages", () => {
    it("deletes the row and every tag of a page the wiki reports as missing", async () => {
      const ids = Array.from({ length: 6 }, (_, i) => i + 1);
      await tmp.insertPages(ids.map((id) => row(id, id + 1, id, "x")));
      await tmp.tag(ids, PageTags.ITEM);
      await tmp.tag([6], PageTags.GE_ITEM);
      const wiki = makeWiki(new Map(ids.slice(0, 5).map((id) => [id, [id + 1, "y"]])));

      const result = await makeDumper(tmp, wiki).dumpDirtyPages();

      expect(result.removed).toEqual([6]);
      expect((await tmp.pages()).map((p) => p.id)).toEqual([1, 2, 3, 4, 5]);
      expect(await tmp.taggedIds(PageTags.ITEM)).toEqual([1, 2, 3, 4, 5]);
      expect(await tmp.taggedIds(PageTags.GE_ITEM)).toEqual([]);
    });

    it("refuses to delete when most of a batch comes back missing", async () => {
      const ids = Array.from({ length: 20 }, (_, i) => i + 1);
      await tmp.insertPages(ids.map((id) => row(id, 2, 1, "x")));
      const wiki = makeWiki(new Map()); // wrong wiki: everything "missing"

      await expect(makeDumper(tmp, wiki).dumpDirtyPages()).rejects.toThrow(/refusing to delete/);
      expect(await tmp.pages()).toHaveLength(20);
    });
  });

  describe("refreshChangedPages", () => {
    it("starts recentchanges 10 minutes before the cursor, filtered to tracked namespaces", async () => {
      await tmp.insertPages([
        { ...row(1, 10, 10, "a"), namespace: 0 },
        { ...row(2, 20, 20, "b"), namespace: 112 },
        { ...row(3, null, null, null), namespace: 4 }, // no text yet: not tracked for RC
      ]);
      const wiki = makeWiki(
        new Map([
          [1, [15, "a2"]],
          [2, [20, "b"]],
        ]),
      );
      wiki.queryChangedPagesSince.mockResolvedValue(
        new Map([
          [1, 15],
          [999, 5], // not in the DB
        ]),
      );
      const since = new Date(Date.now() - 60 * 60 * 1000);

      await makeDumper(tmp, wiki).refreshChangedPages(since);

      const [rcStart, namespaces] = wiki.queryChangedPagesSince.mock.calls[0] as unknown as [
        Date,
        number[],
      ];
      expect(rcStart.getTime()).toBe(since.getTime() - RECENT_CHANGES_OVERLAP_MS);
      expect(namespaces).toEqual([0, 112]);
      expect(wiki.queryPagesByIds.mock.calls[0][0]).toEqual([1]);
      const page1 = (await tmp.pages()).find((p) => p.id === 1)!;
      expect([page1.revisionId, page1.fullfetchRevisionId, page1.text]).toEqual([15, 15, "a2"]);
    });

    it("a full refresh that dies half-way leaves the remaining rows to the dirty pass", async () => {
      await tmp.insertPages([row(1, 10, 10, "a"), row(2, 20, 20, "b")]);
      const wiki = makeWiki(
        new Map([
          [1, [10, "a"]],
          [2, [21, "b2"]],
        ]),
      );
      wiki.queryPagesByIds.mockRejectedValueOnce(new Error("network down"));
      const dumper = makeDumper(tmp, wiki);

      // `null` cursor → full refresh; the fetch fails.
      await expect(dumper.refreshChangedPages(null)).rejects.toThrow("network down");
      expect((await tmp.pages()).every((p) => p.fullfetchRevisionId === null)).toBe(true);

      // Next run: the dirty pass picks every invalidated row back up.
      await dumper.dumpDirtyPages();
      const pages = await tmp.pages();
      expect(pages.map((p) => [p.id, p.fullfetchRevisionId, p.text])).toEqual([
        [1, 10, "a"],
        [2, 21, "b2"],
      ]);
    });
  });
});
