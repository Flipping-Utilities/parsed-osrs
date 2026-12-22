import { renameSync, rmSync, writeFileSync } from "fs";

/**
 * Error codes that indicate a transient inability to open a file for
 * writing — typically a Windows sharing violation: antivirus real-time
 * scans, editor/indexer language servers, or a `nest start --watch`
 * restart racing the previous process. Retrying after a short backoff
 * succeeds in practice; permanent errors (ENOSPC, ENOENT dir missing)
 * are rethrown immediately. `rename` over a file another process has open
 * fails the same way (EPERM / EBUSY / EACCES) on Windows.
 */
const TRANSIENT_WRITE_ERRORS = new Set(["EBUSY", "EPERM", "EACCES", "EAGAIN", "UNKNOWN"]);

const RETRY_ATTEMPTS = 5;
const RETRY_BASE_DELAY_MS = 250;

let tmpCounter = 0;

function isTransientWriteError(e: unknown): boolean {
  return (
    typeof e === "object" &&
    e !== null &&
    "code" in e &&
    TRANSIENT_WRITE_ERRORS.has(String((e as { code?: unknown }).code))
  );
}

function sleep(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

async function withRetry(op: () => void, attempts: number): Promise<void> {
  for (let attempt = 1; ; attempt++) {
    try {
      op();
      return;
    } catch (e) {
      if (attempt >= attempts || !isTransientWriteError(e)) {
        throw e;
      }
      await sleep(RETRY_BASE_DELAY_MS * attempt);
    }
  }
}

/**
 * Atomic `writeFileSync` with retry-on-transient-lock semantics.
 *
 * The data goes to `<path>.tmp-<pid>-<n>` first and is then renamed over
 * `path`, so a crash or OOM kill mid-write never leaves a truncated file
 * behind: readers see either the old content or the new one. The temp file
 * is removed if the write or the rename fails.
 *
 * On Windows, another process holding the target (AV scanner, JSON
 * language server, a --watch restart) makes `open` / `rename` fail with
 * EBUSY, EPERM or UNKNOWN (-4094) for the instant the file is locked. Each
 * step is retried with linear backoff, and the last error is rethrown if the
 * lock persists (or the error is not transient).
 */
export async function safeWriteFileSync(
  path: string,
  data: string,
  attempts = RETRY_ATTEMPTS,
): Promise<void> {
  const tmp = `${path}.tmp-${process.pid}-${tmpCounter++}`;
  try {
    await withRetry(() => writeFileSync(tmp, data), attempts);
    await withRetry(() => renameSync(tmp, path), attempts);
  } catch (e) {
    try {
      rmSync(tmp, { force: true });
    } catch {
      // Best effort: surface the original error, not the cleanup one.
    }
    throw e;
  }
}
