# OSRS Cloud Wiki Scraper

Scrapes the [OSRS Wiki](https://oldschool.runescape.wiki/) via the MediaWiki API, parses wikitext markup into structured JSON, and commits the results under `data/`.

Also supports the [RS3 Wiki](https://runescape.wiki/) — see [RS3 pipeline](#rs3-pipeline) below.

The repository root is the scraper (all paths below are relative to it). `data/` is
written by the daily cron (see [Scheduled refresh](#scheduled-refresh-dockerfilecron)); never
commit changes under `data/` by hand. Consumers read `data/items/all-items.json`,
`all-recipes.json`, `all-sets.json`, `data/news/all-news.json` and
`data/rs3/items/all-items.json` from `raw.githubusercontent.com`: don't rename or remove
files or fields, or change value types (adding optional fields is fine). See `DATA.md`.

## Repository Layout

```
├── src/
│   ├── main.ts            # Bootstrap: NestJS application context (no HTTP server); exits when the pipeline is done
│   ├── constants/
│   │   ├── paths.ts       # OSRS output paths (DATA_FOLDER, ITEMS_FOLDER, ...); mkdirs them at import
│   │   ├── rs3-paths.ts   # Same for RS3 (data/rs3/)
│   │   ├── tags.ts        # PageTags enum: categorizes wiki pages by type
│   │   └── test-pages.ts  # TestPages: fixture name -> wiki page id
│   ├── data/drop-tables.ts  # Shared drop-table data and rate helpers for the monsters extractor
│   ├── types/             # Output interfaces (Item, Monster, Recipe, Shop, Set, ...), re-exported by index.ts
│   ├── utils/
│   │   ├── wikitext-parser.ts  # parseWikitext(): wtf_wikipedia + OSRS template support (getInfobox, getTemplates, ...)
│   │   ├── brace-utils.ts      # Brace-depth template scanning (extractTemplate, parseTemplateFields)
│   │   ├── variant-utils.ts    # Splits multi-version infoboxes (id1/id2, version1/version2, ...)
│   │   ├── wiki-coercion.ts    # wikiNumber / wikiBool / wikiString / wikiId: infobox string -> typed value
│   │   ├── map-parser.ts       # {{Map}} template parsing
│   │   ├── safe-write.ts       # safeWriteFileSync(): write with retry on transient (Windows) locks
│   │   └── validate.ts         # Missing-field / id validation warnings
│   ├── modules/
│   │   ├── app/
│   │   │   ├── app.module.ts   # Root module: env validation (Joi), picks the OSRS or RS3 pipeline from GAME
│   │   │   └── dev.service.ts  # Entry point (onModuleInit): dump -> extract
│   │   ├── database/
│   │   │   ├── database.service.ts  # Drizzle ORM + libsql; creates tables on boot
│   │   │   ├── schema.ts            # Scraper page store: wiki_page, page_tag, kv
│   │   │   └── output-schema.ts     # Relational schema of the optional `npm run build:db` snapshot
│   │   ├── dumpers/
│   │   │   ├── page-list.dumper.ts      # Page lists per category -> page_tag rows (+ JSON lists)
│   │   │   ├── page-content.dumper.ts   # Page wikitext/HTML -> wiki_page (batched, revid-gated)
│   │   │   ├── module.dumper.ts         # Module:* Lua sources -> data/modules/
│   │   │   └── refresh-changed-pages.ts # Re-fetches pages edited since the last dump (recentchanges)
│   │   ├── extractors/   # One <name>.extractor.ts per dataset, with <name>.extractor.spec.ts beside it
│   │   └── wiki/wikiRequest.service.ts  # MediaWiki client: global 1 req/s throttle, retries, batching
│   └── modules-rs3/      # RS3 pipeline (see below)
├── scripts/
│   ├── daily-publish.sh     # Cron entry point (Dockerfile.cron)
│   ├── build-database.ts    # npm run build:db: JSON -> dist/wiki.sqlite
│   └── dump-test-pages.ts   # npm run fixtures:dump: local DB -> test/pages/*.json
├── test/
│   ├── test-utils.ts     # loadTestPage(id): reads a JSON fixture
│   └── pages/            # Wiki page fixtures (JSON) for unit tests
├── data/                 # Published output (cron-owned), see DATA.md
├── Dockerfile            # One-shot scraper image
└── Dockerfile.cron       # Scheduled refresh image
```

## Architecture

### Two-Phase Pipeline

1. **Dump phase**: fetch raw data from the wiki API into SQLite (`wiki_page`, `page_tag`)
   - `PageListDumper`: page lists by category (items, monsters, shops, ...), stored as tags in `page_tag`
   - `PageContentDumper`: wikitext (+ HTML) for every tagged page missing content, then pages edited since the previous dump
   - `ModuleDumper`: `Module:` Lua sources
   - Redirects/aliases are stored on each page (skipped when `SKIP_REDIRECT_REFRESH=true`)
   - Skipped entirely when the previous dump started less than `MIN_REFRESH_HOURS` ago

2. **Extract phase**: parse stored wikitext into typed JSON
   - Each extractor reads its tagged pages from the DB, parses them with `parseWikitext()` (`src/utils/wikitext-parser.ts`) and writes `data/<dataset>/all-<dataset>.json`
   - Extractors run one after the other in `DevService.extractWikiContent()`; one failing logs an error and the rest still run
   - The whole pipeline runs on boot (`DevService.onModuleInit`), then the process exits

### Key Patterns

- **Wikitext parsing**: `parseWikitext(text)` wraps [`wtf_wikipedia`](https://github.com/spencermountain/wtf_wikipedia) and registers OSRS-specific templates (e.g. `{{sic}}` is stripped). Use `getInfobox("item")`, `getTemplates("map")`, `hasTemplate(...)`. Where wtf_wikipedia mangles nested templates, `src/utils/brace-utils.ts` extracts the raw template text by brace depth (`extractTemplate`, `parseTemplateFields`).
- **Extractors follow a consistent pattern**: export a pure function (e.g. `parseItemFromWikiData`, `parsePrayerFromContent`) that takes wikitext or parsed infobox data + page metadata and returns typed objects. The `@Injectable` class wraps it: reads pages by tag, calls the pure function, writes JSON with `safeWriteFileSync`. Specs test the pure function.
- **Multi-variant pages**: some pages define several versions (potion doses, charged items) with numbered keys (`id1`, `name2`, `version3`, ...). `extractVariants()` (`variant-utils.ts`) splits them into separate records cross-linked through `relatedItems`.
- **Type coercion from wiki**: infobox values are strings like `"+82"`, `"Yes"`, `"1,000"`. Use the helpers in `wiki-coercion.ts` (`wikiNumber`, `wikiBool`, `wikiString`, `wikiId`) instead of `Number()` / string comparisons.
- **Page tags**: pages are categorized by the `PageTags` enum in the `page_tag` table; extractors call `pageListDumper.getPagesFromTag(PageTags.X)`.
- **HTML**: `cheerio` is only used for the item image fallback (`extractImagesFromHtml` in `items.extractor.ts`) and the legacy XML-export parser in `page-content.dumper.ts`. Everything else parses wikitext.

### Data Formats

**Wiki page in the DB** (`wiki_page`, input to extractors):
```ts
{
  id: number;          // wiki page id
  title: string;
  text: string;        // raw wikitext
  html: string | null; // rendered HTML (often empty)
  aliases: string[];   // redirect titles
  revisionId: number;
}
```

**Test page fixtures** (`test/pages/{pageId}.json`):
```ts
{ id: number; title: string; text: string; html: string; aliases: string[]; }
```

## Testing

```bash
npm test                     # vitest run: all specs (src/**/*.spec.ts, scripts/**/*.spec.ts)
npx vitest run src/modules/extractors/items.extractor.spec.ts  # one file
npm run test:cov             # with v8 coverage
npm run lint:check           # oxlint (.oxlintrc.json)
npx tsc --noEmit             # type check (includes scripts/ and specs)
npm run build                # nest build -> dist/src/main.js
```

CI (`.github/workflows/ci.yml`) runs lint, type check, tests and build on every PR.

- **Framework**: Vitest with `globals: true`. Tests are offline: no wiki requests.
- **Fixtures**: real wiki pages stored as JSON in `test/pages/`, referenced by page id via `TestPages` in `src/constants/test-pages.ts`.
- **Pattern**: each extractor has a `.spec.ts` beside it. Specs call `loadTestPage(TestPages.X)`, run `parseWikitext(page.text)` and the extractor's pure function, then assert on the output.

## Recipes for agents

### Add a test fixture

1. You need a local scraper DB that contains the page (`DB_PATH`, default `data/database.sqlite`, filled by a dump).
2. Find the page id (wiki "Page information", or `SELECT id, title FROM wiki_page WHERE title = '...'`).
3. Add it to `TestPages` in `src/constants/test-pages.ts`.
4. `npm run fixtures:dump -- <pageId>` writes `test/pages/<pageId>.json` (no args = every `TestPages` id). It exits non-zero and lists the ids missing from the DB.

### Add a field to an existing dataset

1. Add it to the interface in `src/types/` as **optional** (existing consumers must keep working).
2. Read it in the extractor's pure function with the `wiki-coercion.ts` helpers.
3. Add a spec assertion on a fixture that has the field (add a fixture if needed).
4. If it belongs in the SQLite snapshot, add a column to `output-schema.ts` and map it in `scripts/build-database.ts`.

### Add an extractor

1. Add a `PageTags` value and a page-list method in `page-list.dumper.ts` (category or template based); call it from `DevService.dumpWikiContent()`.
2. Add the output paths to `src/constants/paths.ts` (and `rs3-paths.ts` if RS3 gets it too) and the type in `src/types/`.
3. Create `src/modules/extractors/<name>.extractor.ts`: an exported pure parse function plus an `@Injectable` class that reads `getPagesFromTag(...)` and writes with `safeWriteFileSync`.
4. Register it in `extractors.module.ts` and add a step in `DevService.extractWikiContent()`.
5. Write `<name>.extractor.spec.ts` against fixtures. Document the new file in `DATA.md`.

## Dependencies

- **NestJS** — DI / module system (application context only, no HTTP server)
- **Drizzle ORM + libsql** — SQLite page store (local file or remote libSQL)
- **wtf_wikipedia** — wikitext parsing, wrapped by `src/utils/wikitext-parser.ts`
- **axios** — HTTP client for the MediaWiki API
- **cheerio** — HTML parsing (item image fallback only, see above)
- **joi** — env validation in `app.module.ts`
- **vitest**, **oxlint**, **oxfmt**, **tsx** — dev tooling (`npm run format` uses `.oxfmtrc.json`; don't reformat files you don't otherwise change)

## Environment Variables

Copy `sample.env` to `.env` (loaded by `dotenv`). `app.module.ts` validates the vars it knows with Joi.

| Var | Default | Purpose |
|---|---|---|
| `DATA_FOLDER_PATH` | required (`sample.env`: `data`) | OSRS extracted JSON root |
| `WIKI_FOLDER_PATH` | required (`sample.env`: `data`) | OSRS raw page lists (`page-lists/`, `wiki-pages/`) |
| `DB_PATH` | `data/database.sqlite` | OSRS SQLite page store (ignored when `LIBSQL_URL` is set) |
| `GAME` | `osrs` | `osrs` or `rs3`: which pipeline runs |
| `DATA_FOLDER_PATH_RS3` / `WIKI_FOLDER_PATH_RS3` / `DB_PATH_RS3` | `./data/rs3` / `./wiki-data-rs3` / `data/database-rs3.sqlite` | RS3 equivalents |
| `LIBSQL_URL` / `LIBSQL_AUTH_TOKEN` | unset | Remote libSQL (e.g. Turso) instead of the local file |
| `LIBSQL_URL_RS3` / `LIBSQL_AUTH_TOKEN_RS3` | unset | Same for RS3 |
| `MIN_REFRESH_HOURS` | `0` (always dump) | Skip the dump phase if the last dump started less than this many hours ago (extract still runs) |
| `SKIP_REDIRECT_REFRESH` | `false` | `true` skips the slow alias/redirect sweep |
| `DUMP_ALL_MAINSPACE` | `false` | `true` also registers every ns 0 article (untagged) for the first-link toolkit, see below |
| `DISCORD_USERNAME` | see `buildUserAgent` | Contact put in the wiki `User-Agent` |
| `WIKI_REQUEST_INTERVAL_MS` | `1000` | Minimum ms between wiki requests; never go below 1000 |
| `NODE_ENV` | `development` | `development`, `production`, `test` or `provision` |

`scripts/daily-publish.sh` has its own variables (`STATE_DIR`, `GIT_REMOTE`, `GAMES`, ...), see its header.

## RS3 pipeline

The scraper supports a second, parallel pipeline targeting the RS3 wiki
(`https://runescape.wiki`). It is selected at boot via the `GAME` env var:

| Env var | Default | Purpose |
|---|---|---|
| `GAME` | `osrs` | Selects pipeline. `osrs` keeps the OSRS modules; `rs3` swaps in the RS3 ones. |
| `DB_PATH_RS3` | `data/database-rs3.sqlite` | SQLite file for RS3 pages. Two DB files — OSRS and RS3 never share. |
| `DATA_FOLDER_PATH_RS3` | `./data/rs3` | Extracted JSON root for RS3. |
| `WIKI_FOLDER_PATH_RS3` | `./wiki-data-rs3` | Raw wiki dump root for RS3. |

### Architecture (parallel modules, no OSRS code touched)

```
src/modules-rs3/
├── app/
│   ├── rs3-app.module.ts        # Root RS3 module — wired by AppModule when GAME=rs3
│   └── rs3-dev.service.ts       # Orchestrates RS3 dump → extract pipeline
├── wiki/
│   ├── rs3-wiki.module.ts
│   └── rs3-wiki-request.service.ts  # Subclass of WikiRequestService → runescape.wiki
├── database/
│   ├── rs3-database.module.ts
│   └── rs3-database.service.ts  # Subclass of DatabaseService → DB_PATH_RS3
├── dumpers/
│   ├── rs3-dumpers.module.ts
│   ├── rs3-page-list.dumper.ts
│   ├── rs3-page-content.dumper.ts
│   └── rs3-module.dumper.ts
└── extractors/
    ├── rs3-extractors.module.ts
    └── rs3-*.extractor.ts       # 16 extractors mirroring the OSRS ones
```

The RS3 wiki service and database service **subclass** their OSRS counterparts
(`WikiRequestService`, `DatabaseService`); OSRS behaviour is unchanged.
Output paths live in `src/constants/rs3-paths.ts` rooted at `data/rs3/`.

### Extractor reuse strategy

Each RS3 extractor delegates its parsing to the **OSRS pure function** (e.g.
`parseItemFromWikiData`, `parseMonsterFromContent`) and only re-implements
the orchestration layer (DB read → parse → JSON write). Shared item helpers
(`loadGELimits`, `buildItemIdMap`, `buildItemNameMap`) are exported from the
OSRS `items.extractor.ts` and called by `rs3-items.extractor.ts`, so GE-limit
loading and id/name lookups (current items win over historical ids) stay in
one place. RS3-specific markup differences (e.g. RS3 has no `{{LocLine}}`)
are noted inline per extractor and yield null/empty fields until a
specialised RS3 parser is written.

### RS3-specific tweaks already applied

- **News namespace**: RS3 `Update:` is ns=100 (verified via
  `meta=siteinfo&siprop=namespaces`). OSRS uses ns=112; RS3's ns=112 is
  `Exchange:`.
- **Monsters category**: RS3 uses `Category:Bestiary` (not
  `Category:Monsters` which has 0 pages).
- **GE items**: `Category:Grand Exchange items` exists on RS3 (same as OSRS).
  RS3 infoboxes write `exchange = gemw` (not `yes`) for GE items;
  `parseExchange()` in `items.extractor.ts` maps both to `isOnGrandExchange: true`.
- **Recipes**: RS3 uses `{{Infobox Recipe}}` (not `{{Recipe}}`). The RS3
  extractor normalises RS3 param names (`mat1qty` → `mat1quantity`, `tool`
  → `tools`, etc.) then delegates to the OSRS `parseRecipeProperties`.
- **GE limits**: RS3 has its own `Module:GELimits/data.json` (same
  name -> limit shape as OSRS). Both games fetch it live through their wiki
  client (`action=raw`); if that fails they fall back to the dumped
  `GELimits__data.json.lua` in `data/modules/` (OSRS) or `data/rs3/modules/`
  (RS3), and if neither is usable the
  items step throws rather than writing every item with `limit = 0`.
- **Music / news URLs**: the OSRS pure parsers hardcode
  `oldschool.runescape.wiki`; the RS3 extractors post-process the host to
  `runescape.wiki`.
- **OSRS-only templates** (return 0 on RS3, producing empty output — not
  bugs, just content differences): `{{ItemSpawnLine}}`, `{{CostLine}}`.

### Running

```bash
# OSRS (default)
GAME=osrs npm run start

# RS3
GAME=rs3 DB_PATH_RS3=data/database-rs3.sqlite npm run start
```

## First-link analysis toolkit

Scripts for "Getting to Philosophy"-style network analysis over the dumped wikitext (both
games). Analysis tooling only: nothing here runs in the daily job or writes to `data/`.

```bash
# 0. (once per wiki) complete the mainspace corpus + aliases in the dump DB
#    (live requests: contact User-Agent, 1 req/s, backoff on 429/5xx)
npx tsx scripts/backfill-all-pages.ts
DB_PATH=data/database-rs3.sqlite WIKI_ORIGIN=https://runescape.wiki UA_LABEL=rs3 \
  npx tsx scripts/backfill-all-pages.ts          # RS3 (PHASES=3 for alias repair only)

# 1. extract ordered prose links (+paren/italic flags, redirects resolved)
npx tsx scripts/extract-link-data.ts --wiki=osrs   # -> output/link-analysis/osrs.sqlite
npx tsx scripts/extract-link-data.ts --wiki=rs3

# 2. compute stats per link rank (strict1, 1, 2, 3, 5, last, random)
npx tsx scripts/link-analysis.ts --wiki=osrs --ranks=strict1,1,2,3,5,last,random
#    -> output/link-analysis/<wiki>/{stats-*.json,summary.json,*.csv,graph-rstrict1.json}

# 3. interactive dashboard (wiki/rank switcher, chain walker, CSV exports)
npx tsx scripts/link-lab-server.ts                 # -> http://localhost:8787
```

The link dataset stores every page's prose links in order with `paren` / `italic` flags, so
the canonical first-link game (which skips parenthesised and italicised links) and raw Nth-link
walks are both recomputable from one extraction. All outputs land under git-ignored
`output/link-analysis/`.

The regular dump only registers pages from the tracked categories/templates, so concept articles
("Scimitar", "Boss"...) have no wikitext in the DB. Step 0 fills that gap once; to keep it
filled by the pipeline itself, run the dump with `DUMP_ALL_MAINSPACE=true`
(`PageListDumper.dumpAllPagesPageList`: every ns 0 non-redirect article as an untagged
`wiki_page` row, so extractors ignore it). It is off by default: the first such run fetches
content for every mainspace article (about 1,600 extra batched requests on OSRS).

## Scheduled refresh (`Dockerfile.cron`)

`Dockerfile.cron` builds a long-running image that keeps `data/` up to date in git. The
container idles (`sleep infinity`); any external scheduler (cron, a Kubernetes CronJob, a
PaaS scheduled task, ...) runs `scripts/daily-publish.sh` inside it, e.g. once a day. Each run:

1. takes the lock in `STATE_DIR`, syncs a shallow checkout of `GIT_BRANCH` (default `main`)
   of `GIT_REMOTE` under `$STATE_DIR/repo` (aborting any rebase a killed run left behind;
   on Mondays it also expires the reflog and runs `git gc`),
2. runs the pipeline for each game in `GAMES` (default `osrs rs3`) against the SQLite DBs in
   `$STATE_DIR/db/`, each under `timeout $GAME_TIMEOUT` (default `4h`; the redirect/alias
   sweep only runs on Mondays),
3. restores the output of every game whose pipeline exited non-zero to `HEAD`
   (osrs = `data/` minus `data/rs3`, rs3 = `data/rs3`), so only healthy output is published,
4. runs `scripts/check-data.mjs`, the publish gate: every changed `.json` under `data/` must
   parse, no `*.tmp-*` leftovers, and each key `all-*.json` array must exist and must not
   lose more than 5% of its distinct records versus `HEAD` (exact duplicates count once, so a
   dedupe never trips it). On failure all output is discarded and
   nothing is committed. On success it writes `data/manifest.json` (`schemaVersion`,
   `generatedAt`, `scraper.gitSha` from `SCRAPER_GIT_SHA`, `games`, `failed`, and
   `{count, bytes, sha256}` per key file),
5. commits `data/` as `update - YYYY/MM/DD` (suffix `(failed: <games>)` when a game was
   skipped), replays that single commit onto the freshly fetched remote tip
   (`git rebase --onto FETCH_HEAD HEAD~1`), pushes, and checks the remote tip is our commit.

Exit codes:

- `node dist/src/main.js`: `0` every step succeeded, `2` the pipeline finished but an
  extractor failed or a promise rejected unhandled (the final log line lists them), `1` crash.
- `daily-publish.sh`: `0` published, nothing to publish, or another healthy run holds the lock;
  `1` a game failed (its old output stays published), the gate or the rebase/push failed, or the
  lock has been held for more than `LOCK_STALE_HOURS` (default 6) by a stuck run.

Setup:

- Mount a persistent volume at `STATE_DIR` (default `/state`, owned by uid 1000). Copying
  existing `database.sqlite` / `database-rs3.sqlite` into `$STATE_DIR/db/` skips the multi-hour
  cold dump. A cold dump needs a larger `GAME_TIMEOUT` (pages already fetched are kept, so a
  killed dump resumes on the next run).
- Provide an SSH key with push access to `GIT_REMOTE`, either as a file at
  `$STATE_DIR/ssh/deploy_key` or base64-encoded in `GIT_DEPLOY_KEY_B64`. GitHub's host keys
  are pinned in the image (`/etc/ssh/github_known_hosts`, `StrictHostKeyChecking=yes`);
  refresh them from `https://api.github.com/meta` if GitHub rotates them.
- The wiki User-Agent is `parsed-<game>/1.0 (+https://github.com/Flipping-Utilities/parsed-osrs; <contact>)`;
  the contact defaults to the maintainer and can be overridden with `DISCORD_USERNAME`.
  `WIKI_REQUEST_INTERVAL_MS` cannot go below 1000.
- `MIN_REFRESH_HOURS` defaults to `0` (always dump). Setting it to 24 with a daily schedule
  skips every other dump, since the stamp is taken when a dump starts.
- Build with the `SOURCE_COMMIT` build arg (Coolify passes it) so `data/manifest.json`
  records the scraper commit; `NODE_OPTIONS=--max-old-space-size=8192` is set in the image.
- Allow a scheduler timeout above `GAME_TIMEOUT` x number of games: a daily run takes roughly
  10 min to 1 h per game, longer after a gap.

Each dump re-fetches pages edited on the wiki since the previous dump (`list=recentchanges`,
see `refresh-changed-pages.ts`); if the previous dump is older than 25 days every page is
re-fetched instead.

## GE item categories (market treemap indexes)

`scripts/item-categories/` classifies every Grand Exchange item into category indexes. It is a
manual job, not part of the daily cron:

```bash
# 1. navbox Template: sources -> output/item-categories/templates.json (git-ignored).
#    Category:Navbox templates (+ subcategories), templates transcluded on GE item pages in the DB,
#    and every nav() name in taxonomy.ts. Revid-cached: re-runs only download changed templates.
#    ~50 requests on a cold cache, ~20 after (1 req/s, contact User-Agent).
npm run fetch:templates

# 2. classify (no network)
npm run build:item-categories

# 3. ship to prices.osrs.cloud (vendored copy, then open a PR there)
cp data/item-categories/item-categories.app.json <prices.osrs.cloud checkout>/src/lib/data/item-categories.json
```

Inputs: the scraper DB (`DB_PATH`, default `data/database.sqlite`; the production one lives in
the cron's `$STATE_DIR/db/`) for item page wikitext, `[[Category:]]` tags and transcluded
templates; the template cache above (the DB holds ns 0 only); `Module:Collection log/data.json`
from `data/modules/`; and the extractor output in `data/` (items, recipes, sets, monsters,
skill resources, quests). A missing DB, template cache or collection-log module is a hard
error. `WIKI_EXPORT_XML=<Special:Export dump>` replaces the template cache if needed.

- `taxonomy.ts` holds the rules. **Sector** groups partition the market: each item's `primary`
  is the first matching sector category in declaration order (treemap sector > category).
  **Facet** groups are overlapping indexes (slot, equipment family, per-skill products/inputs,
  economy flags, rollups).
- Every membership carries its evidence (`navbox Potions > combat`, `clog Zulrah`,
  `category Food`, `slot head + style magic`...).
- Navbox membership is page-level: a link to a page covers every item variant on it (doses,
  poison variants, degraded states). Restrict by navbox group path (`nav(name, /path/)`) when a
  navbox links whole pages too broadly.
- Committed outputs in `data/item-categories/`: `item-categories.json` (groups > categories >
  itemIds + `primary`) and `item-categories.app.json`, the compact copy prices.osrs.cloud
  vendors as `src/lib/data/item-categories.json` (read by `src/lib/items/categories.ts`).
- Reports in git-ignored `output/item-categories/`: `item-evidence.json`, `AUDIT.md` and
  `audit.html` (searchable). The audit lists uncategorized items, fallback buckets, sector
  priority conflicts, clog tabs no sector routes, and navboxes on >=3 GE items that no rule
  reads (candidate new categories).
