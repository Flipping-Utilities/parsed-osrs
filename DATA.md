# Wiki data snapshots

Extracted JSON lives under [`data/`](./data) on `main`: OSRS at the top level, RS3 under
[`data/rs3/`](./data/rs3) with the same layout.

## How it is refreshed

A scheduled job runs [`scripts/daily-publish.sh`](./scripts/daily-publish.sh) once a day inside
the [`Dockerfile.cron`](./Dockerfile.cron) image (see "Scheduled refresh" in `AGENTS.md`). Each run:

1. updates the scraper's SQLite page stores (kept on a persistent volume, not in git) with the
   pages edited on the wiki since the previous run,
2. re-extracts every dataset for OSRS, then RS3,
3. commits `data/` to `main` as `update - YYYY/MM/DD` (UTC date) when anything changed.

The slower alias/redirect refresh only runs on Mondays, so a page's `aliases` can lag by up to a
week. A day with no wiki changes produces no commit.

## Files

Paths are for OSRS; RS3 has the same files under `data/rs3/` unless noted.

| Path | Contents |
|---|---|
| `items/all-items.json` | Every item version from `{{Infobox Item}}`: id, name, examine, flags (tradeable, GE, members, ...), value, weight, GE buy limit, options, `equipmentStats` when equipable. Ids are not unique: a few pages share an id (e.g. clue scrolls) |
| `items/all-recipes.json` | Creation recipes (`{{Recipe}}`; RS3 `{{Infobox Recipe}}`): skills, inputs, outputs, tools, facility, ticks |
| `items/all-sets.json` | Item sets (armour sets, ...) and their component item ids. OSRS only |
| `items/all-shops.json` | Shops: location, owner, currency, buy/sell percentages and inventory (stock, restock time, prices) |
| `items/all-spawns.json` | Ground item spawns (`{{ItemSpawnLine}}`): item, coordinates, plane, location |
| `monsters/all-monsters.json` | Monsters: combat stats, bonuses, slayer info, immunities, drops and drop tables |
| `npcs/all-npcs.json` | NPCs: race, location, options, examine |
| `prayers/all-prayers.json` | Prayers: level, drain, effect |
| `spells/all-spells.json` | Spells: spellbook, level, xp, rune cost |
| `locations/all-locations.json` | Locations with map points / polygons |
| `scenery/all-scenery.json` | Scenery objects |
| `quests/all-quests.json` | Quests: number, series, difficulty, length, guide sections |
| `skill-resources/all-skill-resources.json` | Gathering resources (trees, rocks, fishing spots, ...): skill, level, xp, tool, drops |
| `activities/all-activities.json` | Minigames and activities |
| `news/all-news.json` | Game update / news posts (`Update:` pages) |
| `music/all-music.json` | Music tracks: unlock hint, location, file links |
| `templates/<name>.json` | Every use of each wiki template, with its parameters |
| `modules/<Name>.lua` | Source of the wiki's `Module:` Lua pages. Files without the `.lua` suffix are leftovers of an older naming and are no longer updated |
| `page-lists/*.json`, `wiki-pages/wiki-page-list.json` | OSRS only: raw page lists written by the dump phase |

The TypeScript interfaces for most of these are in [`src/types/`](./src/types).

## Consuming the data

Single files are easiest to fetch from raw GitHub, e.g.
`https://raw.githubusercontent.com/Flipping-Utilities/parsed-osrs/main/data/items/all-items.json`.
Treat existing fields as stable; new optional fields can appear at any time.

The history is large (every daily commit rewrites the changed files), so clone shallowly:

```bash
git clone --depth=1 https://github.com/Flipping-Utilities/parsed-osrs.git
```

To fetch only part of the data, add a blobless sparse checkout:

```bash
git clone --depth=1 --filter=blob:none --sparse https://github.com/Flipping-Utilities/parsed-osrs.git
cd parsed-osrs
git sparse-checkout set data/items data/monsters   # OSRS items + monsters only
# or: git sparse-checkout set data/rs3/items       # RS3 items only
```

For the data as of a given date, find the `update - YYYY/MM/DD` commit (e.g.
`git log --oneline -- data/items/all-items.json` or the GitHub commits API) and read the file at
that SHA.

A relational SQLite version of the OSRS items, monsters, shops, recipes, sets and spawns can be
built locally from a checkout with `npm ci && npm run build:db` (writes `dist/wiki.sqlite`).
