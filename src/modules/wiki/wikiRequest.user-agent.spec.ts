import "reflect-metadata";
import { Rs3WikiRequestService } from "../../modules-rs3/wiki/rs3-wiki-request.service";
import {
  DEFAULT_UA_CONTACT,
  WikiRequestService,
  resolveRequestIntervalMs,
} from "./wikiRequest.service";

function userAgentOf(service: WikiRequestService): string {
  // The UA is baked into the axios instance at construction time.
  return (service as unknown as { client: { defaults: { headers: Record<string, string> } } })
    .client.defaults.headers["User-Agent"];
}

describe("wiki User-Agent", () => {
  const saved = process.env.DISCORD_USERNAME;
  afterEach(() => {
    if (saved === undefined) delete process.env.DISCORD_USERNAME;
    else process.env.DISCORD_USERNAME = saved;
  });

  it("names the project and the maintainer contact by default", () => {
    delete process.env.DISCORD_USERNAME;
    expect(DEFAULT_UA_CONTACT).toBe("Anyny0 - antony@osrs.cloud");
    expect(userAgentOf(new WikiRequestService())).toBe(
      "parsed-osrs/1.0 (+https://github.com/Flipping-Utilities/parsed-osrs; Anyny0 - antony@osrs.cloud)",
    );
  });

  it("treats an empty DISCORD_USERNAME as unset", () => {
    process.env.DISCORD_USERNAME = "  ";
    expect(userAgentOf(new WikiRequestService())).toContain("; Anyny0 - antony@osrs.cloud)");
  });

  it("uses DISCORD_USERNAME as the contact when set", () => {
    process.env.DISCORD_USERNAME = "someone - someone@example.com";
    expect(userAgentOf(new WikiRequestService())).toBe(
      "parsed-osrs/1.0 (+https://github.com/Flipping-Utilities/parsed-osrs; someone - someone@example.com)",
    );
  });

  it("keeps the game label for RS3", () => {
    delete process.env.DISCORD_USERNAME;
    expect(userAgentOf(new Rs3WikiRequestService())).toMatch(/^parsed-rs3\/1\.0 \(\+https:/);
  });
});

describe("resolveRequestIntervalMs", () => {
  it("defaults to 1000 ms", () => {
    expect(resolveRequestIntervalMs(undefined)).toBe(1000);
    expect(resolveRequestIntervalMs("")).toBe(1000);
  });

  it("never goes below 1000 ms, even for 0 or garbage", () => {
    expect(resolveRequestIntervalMs("0")).toBe(1000);
    expect(resolveRequestIntervalMs("250")).toBe(1000);
    expect(resolveRequestIntervalMs("-5")).toBe(1000);
    expect(resolveRequestIntervalMs("abc")).toBe(1000);
  });

  it("honours slower intervals", () => {
    expect(resolveRequestIntervalMs("1500")).toBe(1500);
  });
});
