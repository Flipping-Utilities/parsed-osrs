import * as fs from "fs";
import { mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from "fs";
import { tmpdir } from "os";
import path from "path";
import { safeWriteFileSync } from "./safe-write";

vi.mock("fs", async (importOriginal) => {
  const actual = await importOriginal<typeof import("fs")>();
  return { ...actual, renameSync: vi.fn(actual.renameSync) };
});

describe("safeWriteFileSync", () => {
  let dir: string;

  beforeEach(() => {
    dir = mkdtempSync(path.join(tmpdir(), "safe-write-"));
  });

  afterEach(() => {
    vi.mocked(fs.renameSync).mockClear();
    rmSync(dir, { recursive: true, force: true });
  });

  it("writes the file content", async () => {
    const target = path.join(dir, "out.json");
    await safeWriteFileSync(target, '{"ok":true}');
    expect(readFileSync(target, "utf8")).toBe('{"ok":true}');
  });

  it("replaces an existing file and leaves no temp file behind", async () => {
    const target = path.join(dir, "out.json");
    writeFileSync(target, "old");
    await safeWriteFileSync(target, "new");
    expect(readFileSync(target, "utf8")).toBe("new");
    expect(readdirSync(dir)).toEqual(["out.json"]);
  });

  it("writes through a temp file that is renamed over the target", async () => {
    const target = path.join(dir, "out.json");
    await safeWriteFileSync(target, "x");
    const [from, to] = vi.mocked(fs.renameSync).mock.calls[0];
    expect(path.basename(String(from))).toMatch(/^out\.json\.tmp-(\d+)-\d+$/);
    expect(path.basename(String(from))).toContain(`.tmp-${process.pid}-`);
    expect(to).toBe(target);
  });

  it("rethrows non-transient errors immediately", async () => {
    // The parent directory does not exist: ENOENT is not a transient lock
    // error, so it must surface on the first attempt.
    const target = path.join(dir, "missing", "out.json");
    await expect(safeWriteFileSync(target, "nope")).rejects.toMatchObject({ code: "ENOENT" });
  });

  it("retries a transiently locked rename", async () => {
    const target = path.join(dir, "out.json");
    writeFileSync(target, "old");
    vi.mocked(fs.renameSync).mockImplementationOnce(() => {
      throw Object.assign(new Error("locked"), { code: "EBUSY" });
    });
    await safeWriteFileSync(target, "new");
    expect(fs.renameSync).toHaveBeenCalledTimes(2);
    expect(readFileSync(target, "utf8")).toBe("new");
  });

  it("keeps the old content and removes the temp file when the rename fails", async () => {
    const target = path.join(dir, "out.json");
    writeFileSync(target, "old");
    vi.mocked(fs.renameSync).mockImplementation(() => {
      throw Object.assign(new Error("locked"), { code: "EBUSY" });
    });
    try {
      await expect(safeWriteFileSync(target, "new", 1)).rejects.toMatchObject({ code: "EBUSY" });
    } finally {
      vi.mocked(fs.renameSync).mockReset();
      const actual = await vi.importActual<typeof import("fs")>("fs");
      vi.mocked(fs.renameSync).mockImplementation(actual.renameSync);
    }
    expect(readFileSync(target, "utf8")).toBe("old");
    expect(readdirSync(dir)).toEqual(["out.json"]);
  });

  it("does not leave a temp file when the target is a directory", async () => {
    const target = path.join(dir, "taken");
    mkdirSync(target);
    await expect(safeWriteFileSync(target, "nope", 1)).rejects.toThrow();
    expect(readdirSync(dir)).toEqual(["taken"]);
  });
});
