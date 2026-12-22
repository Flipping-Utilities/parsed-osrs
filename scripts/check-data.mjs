#!/usr/bin/env node
// Pre-commit gate for the daily publish (scripts/daily-publish.sh).
//
// Run from the root of the data checkout, after the scrape and before
// `git add`. It compares the working tree with HEAD and fails (exit 1) when:
//   - a changed or added `.json` file under data/ does not parse,
//   - a key `all-*.json` file is missing, is not an array, or lost more than
//     MAX_DROP_RATIO of its distinct records compared with HEAD (exact
//     duplicate records are counted once, so removing duplicates never trips
//     the gate),
//   - a `*.tmp-<pid>-<n>` file from an interrupted atomic write is present.
// On success it writes data/manifest.json (provenance + per-file counts and
// hashes for the key files).
//
// Plain node, no dependencies. Env:
//   GAMES            games that ran (default "osrs rs3")
//   FAILED_GAMES     games whose scrape failed (their output was restored)
//   SCRAPER_GIT_SHA  commit the scraper image was built from (default unknown)
//   SCRAPER_IMAGE_TAG  optional image tag / deploy id
//
// Usage: node scripts/check-data.mjs [--no-manifest]
import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";
import { existsSync, readFileSync, writeFileSync } from "node:fs";
import { pathToFileURL } from "node:url";

export const MANIFEST_PATH = "data/manifest.json";
export const SCHEMA_VERSION = 1;
/** A key file may lose at most this share of its records in one run. */
export const MAX_DROP_RATIO = 0.05;
/** ...and small lists may always lose this many (one or two pages renamed). */
export const MIN_ALLOWED_DROP = 2;

/** Output root of each game, relative to the repo root. */
export const GAME_ROOTS = { osrs: "data", rs3: "data/rs3" };

/** The array outputs every consumer relies on, relative to a game root. */
export const KEY_FILES = [
  "items/all-items.json",
  "items/all-recipes.json",
  "items/all-sets.json",
  "items/all-shops.json",
  "items/all-spawns.json",
  "monsters/all-monsters.json",
  "npcs/all-npcs.json",
  "news/all-news.json",
  "quests/all-quests.json",
  "prayers/all-prayers.json",
  "spells/all-spells.json",
  "locations/all-locations.json",
  "scenery/all-scenery.json",
  "skill-resources/all-skill-resources.json",
  "activities/all-activities.json",
  "music/all-music.json",
];

const TMP_FILE_RE = /\.tmp-\d+-\d+$/;

export function splitList(value) {
  return (value ?? "").split(/[\s,]+/).filter(Boolean);
}

/** Key file paths (repo-relative) for the given games. */
export function keyFilesFor(games) {
  return games
    .filter((g) => GAME_ROOTS[g])
    .flatMap((g) => KEY_FILES.map((f) => `${GAME_ROOTS[g]}/${f}`));
}

/** Splits `git ... -z` output into paths. */
export function parseNulList(out) {
  return out.split("\0").filter(Boolean);
}

export function isJsonPath(rel) {
  return rel.endsWith(".json");
}

export function isTmpFile(rel) {
  return TMP_FILE_RE.test(rel);
}

/**
 * Returns an error message when a key file shrank too much, else null.
 * `oldCount` null means the file is new (nothing to compare against).
 */
export function checkShrink(rel, oldCount, newCount) {
  if (oldCount == null || oldCount === 0) return null;
  const drop = oldCount - newCount;
  if (drop <= MIN_ALLOWED_DROP) return null;
  if (drop / oldCount <= MAX_DROP_RATIO) return null;
  const pct = ((drop / oldCount) * 100).toFixed(1);
  return `${rel}: record count dropped ${oldCount} -> ${newCount} (-${pct}%, limit ${MAX_DROP_RATIO * 100}%)`;
}

/** Number of distinct records in an array (exact duplicates counted once). */
export function distinctCount(records) {
  return new Set(records.map((r) => JSON.stringify(r))).size;
}

/** Parses JSON text; returns `{ value }` or `{ error }`. */
export function tryParse(text) {
  try {
    return { value: JSON.parse(text) };
  } catch (e) {
    return { error: e instanceof Error ? e.message : String(e) };
  }
}

export function fileEntry(buf, count) {
  const entry = {};
  if (count != null) entry.count = count;
  entry.bytes = buf.length;
  entry.sha256 = createHash("sha256").update(buf).digest("hex");
  return entry;
}

export function buildManifest({ generatedAt, gitSha, imageTag, games, failed, files }) {
  const sorted = Object.fromEntries(Object.entries(files).sort(([a], [b]) => a.localeCompare(b)));
  return {
    schemaVersion: SCHEMA_VERSION,
    generatedAt,
    scraper: { gitSha: gitSha || "unknown", imageTag: imageTag || null },
    games,
    failed,
    files: sorted,
  };
}

/**
 * Core check, with git and the file system injected so it can be tested.
 * `git` provides `changedPaths()`, `headHas(rel)`, `headContent(rel)`.
 * Returns `{ errors, files }` where `files` holds manifest entries for the
 * key files present in the working tree.
 */
export function checkData({ games, git, readFile, exists }) {
  const errors = [];
  const changed = git.changedPaths().filter((p) => p.startsWith("data/"));
  const changedSet = new Set(changed);

  let parsed = 0;
  for (const rel of changed) {
    if (isTmpFile(rel)) {
      errors.push(`${rel}: leftover temp file from an interrupted write`);
      continue;
    }
    if (!isJsonPath(rel) || rel === MANIFEST_PATH || !exists(rel)) continue;
    const res = tryParse(readFile(rel).toString("utf8"));
    if (res.error) errors.push(`${rel}: invalid JSON (${res.error})`);
    parsed++;
  }

  const files = {};
  for (const rel of keyFilesFor(games)) {
    if (!exists(rel)) {
      if (git.headHas(rel)) errors.push(`${rel}: missing (present in HEAD)`);
      continue;
    }
    const buf = readFile(rel);
    const res = tryParse(buf.toString("utf8"));
    if (res.error) {
      // Already reported above when the file changed.
      if (!changedSet.has(rel)) errors.push(`${rel}: invalid JSON (${res.error})`);
      continue;
    }
    if (!Array.isArray(res.value)) {
      errors.push(`${rel}: expected a JSON array`);
      continue;
    }
    const count = res.value.length;
    if (changedSet.has(rel) && git.headHas(rel)) {
      const old = tryParse(git.headContent(rel));
      const oldCount = Array.isArray(old.value) ? distinctCount(old.value) : null;
      const shrink = checkShrink(rel, oldCount, distinctCount(res.value));
      if (shrink) errors.push(shrink);
    }
    files[rel] = fileEntry(buf, count);
  }
  return { errors, files, changedCount: changed.length, parsedCount: parsed };
}

function realGit() {
  const run = (args) =>
    execFileSync("git", args, { encoding: "utf8", maxBuffer: 1024 * 1024 * 1024 });
  return {
    changedPaths: () => {
      // Both lists are repo-root relative (we run from the repo root).
      const tracked = parseNulList(run(["diff", "--name-only", "-z", "HEAD", "--", "data"]));
      const untracked = parseNulList(
        run(["ls-files", "-z", "--others", "--exclude-standard", "--", "data"]),
      );
      return [...new Set([...tracked, ...untracked])];
    },
    headHas: (rel) => {
      try {
        execFileSync("git", ["cat-file", "-e", `HEAD:${rel}`], { stdio: "ignore" });
        return true;
      } catch {
        return false;
      }
    },
    headContent: (rel) => run(["show", `HEAD:${rel}`]),
  };
}

function main(argv) {
  const games = splitList(process.env.GAMES || "osrs rs3");
  const failed = splitList(process.env.FAILED_GAMES);
  const { errors, files, changedCount, parsedCount } = checkData({
    games,
    git: realGit(),
    readFile: (rel) => readFileSync(rel),
    exists: (rel) => existsSync(rel),
  });
  if (errors.length > 0) {
    console.error(`[check-data] FAILED: ${errors.length} problem(s), not publishing:`);
    for (const e of errors) console.error(`[check-data]   ${e}`);
    return 1;
  }
  console.log(
    `[check-data] ok: ${changedCount} changed path(s), ${parsedCount} JSON file(s) parsed, ` +
      `${Object.keys(files).length} key file(s) checked`,
  );
  if (!argv.includes("--no-manifest")) {
    const manifest = buildManifest({
      generatedAt: new Date().toISOString(),
      gitSha:
        process.env.SCRAPER_GIT_SHA && process.env.SCRAPER_GIT_SHA !== "unknown"
          ? process.env.SCRAPER_GIT_SHA
          : process.env.SOURCE_COMMIT,
      imageTag: process.env.SCRAPER_IMAGE_TAG,
      games,
      failed,
      files,
    });
    writeFileSync(MANIFEST_PATH, `${JSON.stringify(manifest, null, 2)}\n`);
    console.log(`[check-data] wrote ${MANIFEST_PATH}`);
  }
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exitCode = main(process.argv.slice(2));
}
