# parsed-osrs UI

Static site (GitHub Pages) for browsing the wiki data on `main` and seeing how it changes, snapshot by snapshot.
This branch (`ui`) is an orphan branch: it holds only the site and its build, never the data.

- **Changes**: one row per commit on `main` that touched `data/`, with a chart of added / changed / removed
  entries per snapshot. A snapshot page shows, per dataset, the entries added, removed and changed (field by field),
  template invocations added / removed, and Lua module patches (daily price / volume modules hidden by default).
- **Browse**: every dataset at the latest snapshot, searchable, with an entry page showing the full record and its
  change history.

## Layout

| Path | What |
|---|---|
| `build/build.mjs` | Walks the history of `main`, diffs consecutive snapshots, writes `dist/data/` |
| `site/` | `index.html`, `app.js`, `style.css`, `keys.js` (entry keys shared with the build) |
| `.github/workflows/pages.yml` | Build + deploy to Pages |

Entries are matched by a per-dataset key (`site/keys.js`): `id` for items / monsters / npcs / scenery / sets,
`pageId` for news, id + coordinates for spawns, name + skill for skill resources, `name` otherwise. Some keys are
shared by several entries (e.g. item variants with the same id): identical entries are dropped and the rest are
paired in order.

Large steps (schema changes touching every entry) keep at most 300 detailed entries per dataset and category,
plus per-field counts; the per-entry history still lists every step.

## Local

```sh
git clone https://github.com/Flipping-Utilities/parsed-osrs.git ../parsed-osrs   # main, full history
node --max-old-space-size=8192 build/build.mjs --repo ../parsed-osrs --out dist/data
cp site/* dist/ && npx serve dist
```

## Refreshing

GitHub runs scheduled and `push: main` triggers only from workflows on the default branch, so this workflow runs
on pushes to `ui` and on dispatch: `gh workflow run pages.yml --ref ui`. To refresh after every data commit, add
a small workflow on `main` that dispatches it, e.g.

```yaml
on: { push: { branches: [main], paths: ['data/**'] } }
permissions: { actions: write }
jobs:
  ui:
    runs-on: ubuntu-latest
    steps:
      - run: gh workflow run pages.yml --ref ui -R ${{ github.repository }}
        env: { GH_TOKEN: '${{ github.token }}' }
```
