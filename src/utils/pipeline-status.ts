/**
 * Process-wide record of pipeline steps that failed.
 *
 * The dev services keep going after a failed extractor so the other outputs
 * still refresh, but the run as a whole must not look healthy: `main.ts`
 * reads this list once the pipeline is done and exits with
 * {@link EXIT_STEPS_FAILED}, so `scripts/daily-publish.sh` treats the game as
 * failed and does not publish its output.
 */

/** Exit code when the pipeline finished but at least one step failed. */
export const EXIT_STEPS_FAILED = 2;

const failedSteps: string[] = [];

export function recordStepFailure(step: string): void {
  failedSteps.push(step);
}

export function getFailedSteps(): readonly string[] {
  return failedSteps;
}

/** Test helper: forget every recorded failure. */
export function resetPipelineStatus(): void {
  failedSteps.length = 0;
}

/**
 * Runs each step in order. A step that throws is logged through `onError`
 * and recorded, then the next step runs. Returns the names of the steps
 * that failed in this call.
 */
export async function runSteps(
  steps: ReadonlyArray<readonly [string, () => Promise<unknown>]>,
  onError: (name: string, error: unknown) => void,
): Promise<string[]> {
  const failed: string[] = [];
  for (const [name, step] of steps) {
    try {
      await step();
    } catch (e) {
      onError(name, e);
      recordStepFailure(name);
      failed.push(name);
    }
  }
  return failed;
}

/** One-line summary for the end of a run. */
export function summarizeFailures(failed: readonly string[]): string {
  return failed.length === 0
    ? "Pipeline finished: all steps succeeded"
    : `Pipeline finished with ${failed.length} failed step(s): ${failed.join(", ")}`;
}
