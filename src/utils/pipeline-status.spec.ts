import {
  getFailedSteps,
  recordStepFailure,
  resetPipelineStatus,
  runSteps,
  summarizeFailures,
} from "./pipeline-status";

describe("pipeline status", () => {
  afterEach(() => resetPipelineStatus());

  it("runs every step and records the ones that throw", async () => {
    const ran: string[] = [];
    const errors: string[] = [];
    const failed = await runSteps(
      [
        ["items", async () => void ran.push("items")],
        [
          "recipes",
          async () => {
            throw new Error("boom");
          },
        ],
        ["news", async () => void ran.push("news")],
      ],
      (name) => errors.push(name),
    );
    expect(ran).toEqual(["items", "news"]);
    expect(failed).toEqual(["recipes"]);
    expect(errors).toEqual(["recipes"]);
    expect(getFailedSteps()).toEqual(["recipes"]);
  });

  it("keeps failures recorded outside runSteps", () => {
    recordStepFailure("unhandledRejection");
    expect(getFailedSteps()).toEqual(["unhandledRejection"]);
  });

  it("summarises the run in one line", () => {
    expect(summarizeFailures([])).toBe("Pipeline finished: all steps succeeded");
    expect(summarizeFailures(["items", "news"])).toBe(
      "Pipeline finished with 2 failed step(s): items, news",
    );
  });
});
