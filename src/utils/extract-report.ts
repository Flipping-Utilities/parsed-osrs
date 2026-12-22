import { mkdirSync, writeFileSync } from "fs";
import path from "path";
import { EXTRACT_REPORTS_FOLDER } from "../constants/paths";

/** Something wrong with one wiki page, recorded instead of failing the whole extractor. */
export interface ExtractIssue {
  /** "error": the page threw and produced no records; "warning": records emitted, with gaps. */
  level: "error" | "warning";
  pageId?: number;
  title?: string;
  message: string;
  /** Extra context, e.g. the unresolved names. */
  details?: unknown;
}

interface LoggerLike {
  error(message: string): void;
  warn(message: string): void;
}

/**
 * Per-page error isolation for an extractor run: {@link ExtractReport.forPage}
 * catches whatever one page throws, logs it once with the page id/title, and
 * records it, so a single malformed page can no longer abort the extractor
 * (which used to leave the previous JSON silently in place). {@link write}
 * saves the issues to `<EXTRACT_REPORTS_FOLDER>/extract-<name>.json`, outside
 * the published `data/` tree.
 */
export class ExtractReport {
  readonly issues: ExtractIssue[] = [];

  constructor(
    readonly extractor: string,
    private readonly logger?: LoggerLike,
  ) {}

  /** Runs `fn` for one page; returns its result, or `null` if it threw. */
  async forPage<T>(
    page: { id: number; title?: string | null },
    fn: () => Promise<T> | T,
  ): Promise<T | null> {
    try {
      return await fn();
    } catch (e) {
      const message = e instanceof Error ? e.message : String(e);
      this.issues.push({
        level: "error",
        pageId: page.id,
        ...(page.title && { title: page.title }),
        message,
      });
      const label = `page ${page.id}${page.title ? ` "${page.title}"` : ""}`;
      this.logger?.error(`${this.extractor}: ${label} failed, skipped: ${message}`);
      return null;
    }
  }

  /** Records a non-fatal problem (not logged: callers usually already warn). */
  warn(page: { id?: number; title?: string | null }, message: string, details?: unknown): void {
    this.issues.push({
      level: "warning",
      ...(page.id !== undefined && { pageId: page.id }),
      ...(page.title && { title: page.title }),
      message,
      ...(details !== undefined && { details }),
    });
  }

  get errorCount(): number {
    return this.issues.filter((i) => i.level === "error").length;
  }

  /**
   * Writes the report (always, so a clean run replaces a stale one) and logs
   * a one-line summary when there were errors. Never throws: a report that
   * can't be written must not fail the extraction.
   */
  write(folder = EXTRACT_REPORTS_FOLDER): string | null {
    const file = path.join(folder, `extract-${this.extractor}.json`);
    const errors = this.errorCount;
    if (errors) {
      this.logger?.warn(`${this.extractor}: ${errors} page(s) failed; see ${file}`);
    }
    try {
      mkdirSync(folder, { recursive: true });
      const report = {
        extractor: this.extractor,
        generatedAt: new Date().toISOString(),
        errors,
        warnings: this.issues.length - errors,
        issues: this.issues,
      };
      writeFileSync(file, JSON.stringify(report, null, 2));
      return file;
    } catch (e) {
      this.logger?.warn(`${this.extractor}: could not write ${file}: ${String(e)}`);
      return null;
    }
  }
}

/**
 * Extractors that resolve item names (monsters, sets, recipes, shops, spells,
 * skill resources) read the items index from all-items.json. Fail the whole
 * extractor up front with a clear message when it's missing, instead of a
 * `Cannot read properties of null` on every page.
 */
export function requireItemIndex(
  items: { getAllItems(): unknown[] | null },
  extractor: string,
  file: string,
): void {
  const all = items.getAllItems();
  if (!all || !all.length) {
    throw new Error(
      `${extractor}: the items index (${file}) is missing, empty or unreadable; ` +
        "run the items extractor first",
    );
  }
}
