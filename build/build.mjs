#!/usr/bin/env node
// Builds the static data for the parsed-osrs UI from the git history of `main`.
//
//   node build/build.mjs --repo <checkout of main> --out dist/data [--ref main]
//
// Every commit on <ref> that touches data/ is a snapshot. For each pair of consecutive snapshots it
// diffs the changed files only (git diff --raw), so a run over the whole history stays cheap:
//   - data/[rs3/]<folder>/all-<name>.json: entries matched by a per-dataset key, field-level changes
//   - data/[rs3/]templates/<name>.json: template invocations added / removed (multiset)
//   - data/[rs3/]modules/<name>: Lua source, kept as a unified git patch
// Output (all JSON):
//   index.json                     snapshots + per-step summary + dataset list
//   steps/<n>.json                 details of step n (snapshot n-1 -> n), capped per dataset
//   history/<game>/<dataset>.json  key -> [step numbers that touched it]
//   latest/<game>/<dataset>.json   the dataset at the newest snapshot (for browsing)
import { execFileSync } from 'node:child_process';
import { mkdirSync, writeFileSync, rmSync } from 'node:fs';
import { join } from 'node:path';
import { keyOf, labelOf } from '../site/keys.js';

const args = Object.fromEntries(
  process.argv.slice(2).reduce((acc, a, i, all) => (a.startsWith('--') ? [...acc, [a.slice(2), all[i + 1]]] : acc), []),
);
const REPO = args.repo ?? '.';
const OUT = args.out ?? 'dist/data';
const REF = args.ref ?? 'main';

const MAX_DETAILS = 300; // detailed entries per dataset per step and category
const MAX_TEMPLATE_ROWS = 100;
const MAX_PATCH = 150_000; // bytes of module patch kept per module per step
const MAX_STEP_PATCH = 4_000_000; // bytes of module patches kept per step
// Modules regenerated from live data every day (prices, volumes, 200m xp counts): shown, but hidden by default.
const NOISY_MODULE = /^(GE|LastPrices|200mxp)/;
const SKIP_FOLDERS = new Set(['page-lists', 'wiki-pages']);

const git = (...a) => execFileSync('git', ['-C', REPO, ...a], { maxBuffer: 1 << 30, encoding: 'utf8' });
// Blob cache filled in bulk by prefetch() (one git cat-file --batch per step instead of one process per file).
const blobs = new Map();
function prefetch(shas) {
  const want = [...new Set(shas)].filter((s) => !ZERO.test(s) && !blobs.has(s));
  for (let i = 0; i < want.length; i += 2000) {
    const part = want.slice(i, i + 2000);
    const buf = execFileSync('git', ['-C', REPO, 'cat-file', '--batch'], { input: part.join('\n') + '\n', maxBuffer: 2 ** 31 });
    let pos = 0;
    while (pos < buf.length) {
      const nl = buf.indexOf(10, pos);
      const [sha, , size] = buf.toString('utf8', pos, nl).split(' ');
      const start = nl + 1;
      blobs.set(sha, buf.toString('utf8', start, start + Number(size)));
      pos = start + Number(size) + 1;
    }
  }
}
const blob = (sha) => {
  if (!blobs.has(sha)) prefetch([sha]);
  return blobs.get(sha);
};
const ZERO = /^0+$/;

// ---------- diffing ----------
const stable = (v) => JSON.stringify(v);

// Field-level diff of two JSON values. Arrays of objects are diffed as multisets (added / removed elements);
// other arrays and scalars as before -> after.
function diffValue(a, b, path, out) {
  if (stable(a) === stable(b)) return;
  const isObj = (v) => v && typeof v === 'object' && !Array.isArray(v);
  if (isObj(a) && isObj(b)) {
    for (const k of new Set([...Object.keys(a), ...Object.keys(b)])) diffValue(a[k], b[k], path ? `${path}.${k}` : k, out);
    return;
  }
  if (Array.isArray(a) && Array.isArray(b) && [...a, ...b].some((x) => x && typeof x === 'object')) {
    const { added, removed } = multisetDiff(a, b);
    // Same elements in another order: not a change.
    if (added.length || removed.length) out.push({ path, added, removed });
    return;
  }
  out.push({ path, before: a, after: b });
}

function multisetDiff(a, b) {
  const counts = new Map();
  for (const x of a) counts.set(stable(x), (counts.get(stable(x)) ?? 0) + 1);
  const added = [];
  for (const x of b) {
    const s = stable(x);
    const n = counts.get(s) ?? 0;
    if (n > 0) counts.set(s, n - 1);
    else added.push(x);
  }
  const removed = [];
  for (const [s, n] of counts) for (let i = 0; i < n; i++) removed.push(JSON.parse(s));
  return { added, removed };
}

const groupBy = (rows, key) => {
  const m = new Map();
  for (const r of rows) {
    const k = key(r);
    if (!m.has(k)) m.set(k, []);
    m.get(k).push(r);
  }
  return m;
};

function diffDataset(dataset, oldRows, newRows) {
  const key = keyOf(dataset);
  const A = groupBy(oldRows, key);
  const B = groupBy(newRows, key);
  const res = { added: [], removed: [], changed: [], keys: new Set(), fieldStats: {} };
  for (const k of new Set([...A.keys(), ...B.keys()])) {
    const a = A.get(k) ?? [];
    const b = B.get(k) ?? [];
    // Entries sharing a key: drop identical ones, pair the rest in order.
    const { added, removed } = multisetDiff(a, b);
    if (!added.length && !removed.length) continue;
    let touched = false;
    const pairs = Math.min(added.length, removed.length);
    for (let i = 0; i < pairs; i++) {
      const fields = [];
      diffValue(removed[i], added[i], '', fields);
      if (!fields.length) continue; // only list order changed
      touched = true;
      for (const f of fields) {
        const top = f.path.split('.')[0];
        res.fieldStats[top] = (res.fieldStats[top] ?? 0) + 1;
      }
      res.changed.push({ key: k, label: labelOf(added[i], dataset), fields });
    }
    for (const r of added.slice(pairs)) res.added.push({ key: k, label: labelOf(r, dataset), record: r });
    for (const r of removed.slice(pairs)) res.removed.push({ key: k, label: labelOf(r, dataset), record: r });
    if (touched || added.length !== removed.length) res.keys.add(k);
  }
  const counts = { added: res.added.length, removed: res.removed.length, changed: res.changed.length };
  const truncated = Object.values(counts).some((n) => n > MAX_DETAILS);
  return {
    detail: {
      counts,
      truncated,
      fieldStats: res.fieldStats,
      added: res.added.slice(0, MAX_DETAILS),
      removed: res.removed.slice(0, MAX_DETAILS),
      changed: res.changed.slice(0, MAX_DETAILS),
    },
    keys: res.keys,
  };
}

// ---------- paths ----------
function classify(path) {
  const m = path.match(/^data\/(?:(rs3)\/)?(.+)$/);
  if (!m) return null;
  const game = m[1] ?? 'osrs';
  const rest = m[2];
  let x;
  if ((x = rest.match(/^templates\/(.+)\.json$/))) return { game, kind: 'template', name: x[1] };
  if ((x = rest.match(/^modules\/(.+)$/))) {
    if (x[1].startsWith('.')) return null;
    return { game, kind: 'module', name: x[1] };
  }
  if ((x = rest.match(/^([\w-]+)\/all-([\w-]+)\.json$/)) && !SKIP_FOLDERS.has(x[1]))
    return { game, kind: 'dataset', name: x[2], path };
  return null;
}

const parseJson = (sha) => {
  try {
    const v = JSON.parse(blob(sha));
    return Array.isArray(v) ? v : Object.values(v);
  } catch {
    return null;
  }
};

// ---------- main ----------
const log = git('log', '--first-parent', '--reverse', '--format=%H%x09%cI%x09%s', REF, '--', 'data')
  .trim()
  .split('\n')
  .map((l) => {
    const [sha, date, ...msg] = l.split('\t');
    return { sha, date, message: msg.join('\t') };
  });
console.log(`${log.length} snapshots on ${REF}`);

rmSync(OUT, { recursive: true, force: true });
mkdirSync(join(OUT, 'steps'), { recursive: true });
const write = (rel, v) => {
  const p = join(OUT, rel);
  mkdirSync(join(p, '..'), { recursive: true });
  writeFileSync(p, JSON.stringify(v));
};

const history = {}; // `${game}/${dataset}` -> Map(key -> [step])
const steps = [];
for (let i = 1; i < log.length; i++) {
  const prev = log[i - 1];
  const cur = log[i];
  const raw = git('diff', '--raw', '--no-renames', '--no-abbrev', '-z', prev.sha, cur.sha, '--', 'data');
  const parts = raw.split('\0').filter(Boolean);
  const files = [];
  for (let j = 0; j < parts.length; j += 2) {
    const [, , oldSha, newSha, status] = parts[j].slice(1).split(' ');
    files.push({ oldSha, newSha, status, path: parts[j + 1] });
  }
  blobs.clear();
  prefetch(files.filter((f) => ['dataset', 'template'].includes(classify(f.path)?.kind)).flatMap((f) => [f.oldSha, f.newSha]));
  const step = { n: i, sha: cur.sha, prev: prev.sha, date: cur.date, message: cur.message, datasets: {}, templates: {}, modules: {} };
  const summary = { datasets: {}, templates: {}, modules: {} };
  // One git diff for every modified module of the step (a step can touch thousands of modules), split per file.
  // Added / deleted modules get no patch: they're whole files, linked to the wiki instead.
  const patches = new Map();
  if (files.some((f) => f.status === 'M' && classify(f.path)?.kind === 'module')) {
    const all = git('-c', 'core.quotepath=off', 'diff', '--no-color', '--no-renames', '--diff-filter=M', '-U3',
      prev.sha, cur.sha, '--', 'data/modules', 'data/rs3/modules');
    for (const chunk of all.split(/^diff --git /m).slice(1)) {
      const header = chunk.slice(0, chunk.indexOf('\n'));
      const len = (header.length - 5) / 2;
      patches.set(header.slice(2, 2 + len), 'diff --git ' + chunk);
    }
  }
  let patchBudget = MAX_STEP_PATCH;
  const numstat = new Map();
  if (files.some((f) => classify(f.path)?.kind === 'module')) {
    const out = git('-c', 'core.quotepath=off', 'diff', '--numstat', '--no-renames', '-z', prev.sha, cur.sha, '--', 'data/modules', 'data/rs3/modules');
    for (const rec of out.split('\0').filter(Boolean)) {
      const [a, d, ...p] = rec.split('\t');
      numstat.set(p.join('\t'), [Number(a) || 0, Number(d) || 0]);
    }
  }
  for (const f of files) {
    const c = classify(f.path);
    if (!c) continue;
    const id = `${c.game}/${c.name}`;
    if (c.kind === 'dataset') {
      const oldRows = ZERO.test(f.oldSha) ? [] : parseJson(f.oldSha);
      const newRows = ZERO.test(f.newSha) ? [] : parseJson(f.newSha);
      if (!oldRows || !newRows) continue;
      if (!oldRows.length && newRows.length) {
        // A dataset appearing for the first time: one line, not N "added" entries.
        step.datasets[id] = { newDataset: true, counts: { added: newRows.length, removed: 0, changed: 0 } };
        summary.datasets[id] = { a: newRows.length, r: 0, c: 0, new: true };
        const h = (history[id] ??= new Map());
        for (const r of newRows) {
          const k = keyOf(c.name)(r);
          if (!h.has(k)) h.set(k, [i]);
        }
        continue;
      }
      const { detail, keys } = diffDataset(c.name, oldRows, newRows);
      if (!keys.size) continue;
      step.datasets[id] = detail;
      summary.datasets[id] = { a: detail.counts.added, r: detail.counts.removed, c: detail.counts.changed };
      const h = (history[id] ??= new Map());
      for (const k of keys) {
        const l = h.get(k) ?? [];
        l.push(i);
        h.set(k, l);
      }
    } else if (c.kind === 'template') {
      const a = ZERO.test(f.oldSha) ? [] : parseJson(f.oldSha);
      const b = ZERO.test(f.newSha) ? [] : parseJson(f.newSha);
      if (!a || !b) continue;
      const strip = (rows) => rows.map(({ template, ...rest }) => rest);
      const { added, removed } = multisetDiff(strip(a), strip(b));
      if (!added.length && !removed.length) continue;
      (step.templates[c.game] ??= []).push({
        name: c.name,
        status: f.status,
        counts: { added: added.length, removed: removed.length },
        added: added.slice(0, MAX_TEMPLATE_ROWS),
        removed: removed.slice(0, MAX_TEMPLATE_ROWS),
      });
      summary.templates[c.game] = (summary.templates[c.game] ?? 0) + 1;
    } else if (c.kind === 'module') {
      let patch = patches.get(f.path) ?? '';
      const [adds, dels] = numstat.get(f.path) ?? [0, 0];
      const keep = Math.max(0, Math.min(MAX_PATCH, patchBudget));
      const truncated = patch.length > keep;
      if (truncated) patch = patch.slice(0, keep);
      patchBudget -= patch.length;
      const noisy = NOISY_MODULE.test(c.name);
      (step.modules[c.game] ??= []).push({ name: c.name, status: f.status, noisy, adds, dels, truncated, patch });
      const s = (summary.modules[c.game] ??= { n: 0, noisy: 0 });
      s[noisy ? 'noisy' : 'n']++;
    }
  }
  write(`steps/${i}.json`, step);
  steps.push({ n: i, sha: cur.sha, date: cur.date, message: cur.message, ...summary });
  console.log(`step ${i}/${log.length - 1} ${cur.date.slice(0, 10)} ${Object.keys(summary.datasets).length} datasets`);
}

for (const [id, h] of Object.entries(history)) write(`history/${id}.json`, Object.fromEntries(h));

// Latest snapshot of every dataset, for browsing.
const head = log.at(-1).sha;
const datasets = [];
for (const path of git('ls-tree', '-r', '--name-only', head, 'data').trim().split('\n')) {
  const c = classify(path);
  if (!c || c.kind !== 'dataset') continue;
  const rows = parseJson(git('rev-parse', `${head}:${path}`).trim());
  if (!rows) continue;
  write(`latest/${c.game}/${c.name}.json`, rows);
  datasets.push({ game: c.game, name: c.name, count: rows.length, source: path });
}

write('index.json', {
  generated: new Date().toISOString(),
  repo: 'Flipping-Utilities/parsed-osrs',
  ref: REF,
  head,
  snapshots: log.map(({ sha, date, message }) => ({ sha, date, message })),
  steps,
  datasets,
});
console.log(`done: ${steps.length} steps, ${datasets.length} datasets`);
