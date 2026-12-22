import { mkdtempSync, readFileSync, rmSync } from "fs";
import { tmpdir } from "os";
import path from "path";
import { ExtractReport, requireItemIndex } from "./extract-report";

describe("ExtractReport", () => {
  let dir: string;
  beforeEach(() => {
    dir = mkdtempSync(path.join(tmpdir(), "extract-report-"));
  });
  afterEach(() => rmSync(dir, { recursive: true, force: true }));

  it("isolates a throwing page, logs it once and keeps going", async () => {
    const logger = { error: vi.fn(), warn: vi.fn() };
    const report = new ExtractReport("items", logger);
    const ok = await report.forPage({ id: 1, title: "Good" }, async () => [1]);
    const bad = await report.forPage({ id: 2, title: "Bad" }, () => {
      throw new Error("boom");
    });
    expect(ok).toEqual([1]);
    expect(bad).toBeNull();
    expect(logger.error).toHaveBeenCalledTimes(1);
    expect(logger.error.mock.calls[0][0]).toContain('page 2 "Bad"');

    report.warn({ id: 3, title: "Partial" }, "unresolved", ["Foo"]);
    const file = report.write(dir)!;
    expect(path.basename(file)).toBe("extract-items.json");
    const written = JSON.parse(readFileSync(file, "utf8"));
    expect(written).toMatchObject({ extractor: "items", errors: 1, warnings: 1 });
    expect(written.issues).toEqual([
      { level: "error", pageId: 2, title: "Bad", message: "boom" },
      { level: "warning", pageId: 3, title: "Partial", message: "unresolved", details: ["Foo"] },
    ]);
    expect(logger.warn).toHaveBeenCalledWith(expect.stringContaining("1 page(s) failed"));
  });
});

describe("requireItemIndex", () => {
  it("throws a clear error when all-items.json is missing or empty", () => {
    expect(() => requireItemIndex({ getAllItems: () => null }, "monsters", "x.json")).toThrow(
      /monsters: the items index \(x\.json\) is missing.*run the items extractor first/,
    );
    expect(() => requireItemIndex({ getAllItems: () => [] }, "sets", "x.json")).toThrow();
    expect(() => requireItemIndex({ getAllItems: () => [{}] }, "sets", "x.json")).not.toThrow();
  });
});
