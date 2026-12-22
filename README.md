# parsed-osrs

Scrapes the [Old School RuneScape Wiki](https://oldschool.runescape.wiki/) and the
[RuneScape Wiki](https://runescape.wiki/) through the MediaWiki API and turns their pages into
structured JSON: items, recipes, sets, shops, spawns, monsters and drops, NPCs, prayers, spells,
locations, scenery, quests, skill resources, activities, news, music, plus raw templates and Lua
modules.

The output is refreshed daily and committed under [`data/`](./data) (RS3 under `data/rs3/`).
See [DATA.md](./DATA.md) for the file list and how to download it.

## Quick start

Requires Node 24 (see `.nvmrc`).

```bash
npm ci
cp sample.env .env    # DATA_FOLDER_PATH, WIKI_FOLDER_PATH, DB_PATH, GAME, ...
npm run start         # build + run: dump the wiki into SQLite, then extract JSON into data/
```

The run exits when the pipeline is done. Pages are cached in the SQLite page store (`DB_PATH`,
default `data/database.sqlite`), and later runs only re-fetch pages edited since the previous
dump. A first run against an empty database fetches every page, which takes many hours at the
wiki's 1 request/second limit. Set `GAME=rs3` for the RS3 pipeline.

Set `DISCORD_USERNAME` (or another contact) so the wiki's operators can reach you through the
`User-Agent`. All environment variables are listed in [AGENTS.md](./AGENTS.md#environment-variables).

Other scripts:

| Command | What it does |
|---|---|
| `npm test` | Unit tests (offline, against page fixtures in `test/pages/`) |
| `npm run lint:check` / `npx tsc --noEmit` | Lint / type check |
| `npm run build` | Compile to `dist/` (`npm run start:prod` runs `dist/src/main.js`) |
| `npm run build:db` | Build a relational SQLite snapshot of the OSRS JSON at `dist/wiki.sqlite` |
| `npm run fixtures:dump -- <pageId>` | Write a test fixture from the local page store |

[AGENTS.md](./AGENTS.md) describes the architecture, conventions and how to add an extractor,
field or fixture.

## Credit

All of the content extracted from the wikis belongs to Jagex and the OSRS / RuneScape wiki
teams; this project is only an interface to parse the data.
