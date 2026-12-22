import { parseRate } from "./drop-tables";

describe("parseRate", () => {
  it.each([
    ["1/128", 1 / 128],
    ["~1/50", 1 / 50],
    ["≈ 2/7", 2 / 7],
    ["1/1,024", 1 / 1024],
    ["3/128 (approx.)", 3 / 128],
    ["0.5", 0.5],
    ["", 0],
    ["Varies", 0],
    ["1/0", 0],
  ])("%s", (input, expected) => {
    expect(parseRate(input)).toBeCloseTo(expected, 10);
  });
});
