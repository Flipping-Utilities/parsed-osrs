import { parseItemSpawns, parseSpawnCoordinate } from "./spawn.extractor";

describe("parseSpawnCoordinate", () => {
  it("parses x,y and the key:value suffixes", () => {
    expect(parseSpawnCoordinate("1512,3423")).toEqual({ x: 1512, y: 3423, quantity: 1 });
    expect(parseSpawnCoordinate("2770,4516,qty:3")).toEqual({ x: 2770, y: 4516, quantity: 3 });
    expect(parseSpawnCoordinate("3088,9898,qty: 4")).toEqual({ x: 3088, y: 9898, quantity: 4 });
    // Ranges keep the lower bound; other keys don't shift the quantity.
    expect(parseSpawnCoordinate("2275,5966,qty:2-5")).toEqual({ x: 2275, y: 5966, quantity: 2 });
    expect(parseSpawnCoordinate("3139,3814,qty:6,respawn:90")).toMatchObject({ quantity: 6 });
    // `respawn:45` used to be read as the quantity (`"awn:45"`).
    expect(parseSpawnCoordinate("2906,3538,respawn:45")).toMatchObject({ quantity: 1 });
    expect(parseSpawnCoordinate(" 3238, 6119")).toEqual({ x: 3238, y: 6119, quantity: 1 });
  });

  it("rejects non-coordinates", () => {
    expect(parseSpawnCoordinate("This spawn requires [[telekinetic grab]] to obtain.")).toBeNull();
  });
});

describe("parseItemSpawns", () => {
  const versioned = [
    "{{Infobox Item",
    "|version1 = Red",
    "|version2 = Blue",
    "|name1 = Red thing",
    "|name2 = Blue thing",
    "|id1 = 10",
    "|id2 = 20",
    "}}",
    "{{ItemSpawnLine|name=Blue thing|location=Here|members=Yes|1,2|3,4,qty:5|plane=1}}",
    "{{ItemSpawnLine|name=Green thing|location=There|members=No|7,8}}",
  ].join("\n");

  it("resolves each line's name to its version id", () => {
    const result = parseItemSpawns(versioned)!;
    const line = { id: 20, name: "Blue thing", plane: 1, location: "Here", members: true };
    expect(result.spawns).toEqual([
      { ...line, quantity: 1, x: 1, y: 2 },
      { ...line, quantity: 5, x: 3, y: 4 },
    ]);
  });

  it("skips and reports a name matching no version instead of taking the first id", () => {
    expect(parseItemSpawns(versioned)!.unresolved).toEqual(["Green thing"]);
  });

  it("uses the only id of a single-id page, including id 0", () => {
    const text = [
      "{{Infobox Item|name = Dwarf remains|id = 0}}",
      "{{ItemSpawnLine|name=Dwarf remains|location=Tower|2567,3444|plane=2}}",
      "{{ItemSpawnLine|name=Something else|location=Tower|1,1}}",
    ].join("\n");
    const result = parseItemSpawns(text)!;
    expect(result.spawns.map((s) => [s.id, s.x])).toEqual([
      [0, 2567],
      [0, 1],
    ]);
    expect(result.unresolved).toEqual([]);
  });

  it("returns null without an item infobox", () => {
    expect(parseItemSpawns("no infobox")).toBeNull();
  });
});
