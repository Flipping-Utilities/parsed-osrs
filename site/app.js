import { keyOf, labelOf } from './keys.js';

const DATA = './data';
const view = document.getElementById('view');
const gameSel = document.getElementById('game');
const WIKI = { osrs: 'https://oldschool.runescape.wiki/w/', rs3: 'https://runescape.wiki/w/' };
const ICONS = { osrs: 'https://assets.osrs.cloud/icons/', rs3: 'https://assets.runescape.cloud/icons/' };
const GH = 'https://github.com/Flipping-Utilities/parsed-osrs';
const COLORS = { a: 'var(--add)', c: 'var(--chg)', r: 'var(--del)' };

// ---------- helpers ----------
const esc = (v) =>
  String(v).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
const num = (n) => Number(n).toLocaleString('en-US');
const day = (iso) => iso.slice(0, 10);
const cache = new Map();
const getJson = (path) => {
  if (!cache.has(path))
    cache.set(
      path,
      fetch(`${DATA}/${path}`).then((r) => {
        if (!r.ok) throw new Error(`${path}: ${r.status}`);
        return r.json();
      }),
    );
  return cache.get(path);
};
const gameOf = (id) => id.split('/')[0];
const dsOf = (id) => id.split('/').slice(1).join('/');
const shown = (game) => gameSel.value === 'all' || gameSel.value === game;
const wikiPage = (game, title) => `${WIKI[game]}${encodeURIComponent(String(title).replace(/ /g, '_'))}`;
const entityHref = (game, ds, key) => `#/e/${game}/${ds}/${encodeURIComponent(key)}`;

function thumb(game, ds, record) {
  const id = record?.id;
  if (ds !== 'items' || id === undefined || id === null) return '<span class="thumb empty"></span>';
  return `<span class="thumb"><img loading="lazy" alt="" src="${ICONS[game]}${encodeURIComponent(id)}.png" onerror="this.parentNode.classList.add('empty')"></span>`;
}

function value(v) {
  if (v === undefined) return '<span class="muted">∅</span>';
  if (v === null) return '<span class="muted">null</span>';
  if (typeof v === 'object') return `<pre>${esc(JSON.stringify(v, null, 1))}</pre>`;
  if (typeof v === 'string' && v.length > 200) return `<pre>${esc(v)}</pre>`;
  return esc(JSON.stringify(v));
}

function countChips(c) {
  return [
    c.a ? `<b class="a">+${num(c.a)}</b>` : '',
    c.c ? `<b class="c">~${num(c.c)}</b>` : '',
    c.r ? `<b class="r">−${num(c.r)}</b>` : '',
  ]
    .filter(Boolean)
    .join(' ');
}

// ---------- timeline ----------
function stepTotals(s) {
  const t = { a: 0, c: 0, r: 0 };
  for (const [id, c] of Object.entries(s.datasets)) {
    if (!shown(gameOf(id)) || c.new) continue;
    t.a += c.a;
    t.c += c.c;
    t.r += c.r;
  }
  return t;
}

function chart(steps) {
  const W = 1000;
  const H = 110;
  const bw = W / steps.length;
  const max = Math.max(1, ...steps.map((s) => Math.log1p(Object.values(stepTotals(s)).reduce((x, y) => x + y, 0))));
  const bars = steps
    .map((s, i) => {
      const t = stepTotals(s);
      const total = t.a + t.c + t.r;
      const h = (Math.log1p(total) / max) * (H - 4);
      let y = H;
      const segs = ['a', 'c', 'r']
        .filter((k) => t[k])
        .map((k) => {
          const sh = (t[k] / total) * h;
          y -= sh;
          return `<rect class="bar" data-step="${s.n}" x="${i * bw + 1}" y="${y}" width="${Math.max(1, bw - 2)}" height="${sh}" fill="${COLORS[k]}"><title>${day(s.date)}: +${t.a} ~${t.c} −${t.r}</title></rect>`;
        });
      return segs.join('');
    })
    .join('');
  return `<div class="chart"><svg viewBox="0 0 ${W} ${H}" preserveAspectRatio="none">${bars}</svg>
    <div class="legend"><span><i style="background:var(--add)"></i>added</span><span><i style="background:var(--chg)"></i>changed</span><span><i style="background:var(--del)"></i>removed</span>
    <span>entries per snapshot, log scale · ${day(steps[0].date)} → ${day(steps.at(-1).date)}</span></div></div>`;
}

function stepChips(s) {
  const chips = [];
  for (const [id, c] of Object.entries(s.datasets).sort()) {
    if (!shown(gameOf(id))) continue;
    const label = gameSel.value === 'all' ? id : dsOf(id);
    if (c.new) chips.push(`<span class="chip new">${esc(label)} <b>new</b> ${num(c.a)}</span>`);
    else chips.push(`<span class="chip">${esc(label)} ${countChips(c)}</span>`);
  }
  for (const [game, n] of Object.entries(s.templates)) if (shown(game)) chips.push(`<span class="chip">${game} templates ${num(n)}</span>`);
  for (const [game, m] of Object.entries(s.modules)) {
    if (!shown(game)) continue;
    if (m.n) chips.push(`<span class="chip">${game} modules ${num(m.n)}</span>`);
    else if (m.noisy) chips.push(`<span class="chip muted">${game} data modules ${num(m.noisy)}</span>`);
  }
  return chips;
}

async function timeline() {
  const idx = await getJson('index.json');
  const steps = idx.steps;
  const rows = steps
    .slice()
    .reverse()
    .map((s) => {
      const chips = stepChips(s);
      if (!chips.length) return '';
      return `<a class="step" href="#/step/${s.n}"><span class="date">${day(s.date)}</span><span class="msg">${esc(s.message)}</span>
        <span class="chips">${chips.join('')}</span></a>`;
    })
    .join('');
  view.innerHTML = `<h2>Changes</h2>
    <p class="muted small">Each snapshot is a commit on <a href="${GH}">main</a>. Entries are matched by id (or name) and compared field by field.</p>
    ${chart(steps)}<div class="steps">${rows || '<p class="muted">No changes for this game.</p>'}</div>`;
  view.querySelector('svg').addEventListener('click', (e) => {
    const n = e.target.dataset?.step;
    if (n) location.hash = `#/step/${n}`;
  });
}

// ---------- step detail ----------
function fieldRows(fields) {
  return fields
    .map((f) =>
      'added' in f
        ? `<tr><th>${esc(f.path)}</th><td class="before">${f.removed.map(value).join('') || '<span class="muted">—</span>'}</td><td class="after">${f.added.map(value).join('') || '<span class="muted">—</span>'}</td></tr>`
        : `<tr><th>${esc(f.path)}</th><td class="before">${value(f.before)}</td><td class="after">${value(f.after)}</td></tr>`,
    )
    .join('');
}

function changedEntity(game, ds, e, record) {
  return `<div class="entity">${thumb(game, ds, record ?? { id: Number(e.key) })}<div class="body">
    <a href="${entityHref(game, ds, e.key)}">${esc(e.label)}</a><span class="key">${esc(e.key)}</span>
    <table class="fields"><colgroup><col style="width:22%"><col><col></colgroup>${fieldRows(e.fields)}</table></div></div>`;
}

function recordEntity(game, ds, e) {
  return `<div class="entity">${thumb(game, ds, e.record)}<div class="body">
    <a href="${entityHref(game, ds, e.key)}">${esc(e.label)}</a><span class="key">${esc(e.key)}</span>
    <details><summary class="muted small">record</summary><pre>${esc(JSON.stringify(e.record, null, 1))}</pre></details></div></div>`;
}

const matches = (q, e) => !q || e.label.toLowerCase().includes(q) || String(e.key).toLowerCase().includes(q);

function datasetSection(id, d, q) {
  const game = gameOf(id);
  const ds = dsOf(id);
  if (d.newDataset)
    return `<section class="dataset"><h3>${esc(id)} <span class="chip new"><b>new dataset</b> ${num(d.counts.added)} entries</span>
      <a class="small" href="#/browse/${game}/${ds}">browse</a></h3></section>`;
  const stats = Object.entries(d.fieldStats ?? {})
    .sort((a, b) => b[1] - a[1])
    .map(([k, n]) => `<span class="chip">${esc(k)} <b class="c">${num(n)}</b></span>`)
    .join('');
  const part = (title, list, render, total, cls) => {
    const items = list.filter((e) => matches(q, e));
    if (!total) return '';
    const more = total > list.length ? ` <span class="muted small">(first ${num(list.length)} of ${num(total)})</span>` : '';
    return `<details ${items.length <= 150 ? 'open' : ''}><summary><b class="${cls}">${title} ${num(total)}</b>${more}</summary>
      ${items.map(render).join('') || '<p class="muted small">No match.</p>'}</details>`;
  };
  return `<section class="dataset"><h3>${esc(id)} <span class="chip">${countChips({ a: d.counts.added, c: d.counts.changed, r: d.counts.removed })}</span></h3>
    ${stats ? `<div class="fieldstats"><span class="muted small">fields changed:</span>${stats}</div>` : ''}
    ${part('Added', d.added, (e) => recordEntity(game, ds, e), d.counts.added, 'a')}
    ${part('Changed', d.changed, (e) => changedEntity(game, ds, e), d.counts.changed, 'c')}
    ${part('Removed', d.removed, (e) => recordEntity(game, ds, e), d.counts.removed, 'r')}</section>`;
}

const patchHtml = (p) =>
  p
    .split('\n')
    .map((l) => {
      const cls = l.startsWith('@@') ? 'hunk' : l.startsWith('+') && !l.startsWith('+++') ? 'add' : l.startsWith('-') && !l.startsWith('---') ? 'del' : '';
      return cls ? `<span class="${cls}">${esc(l)}</span>` : esc(l);
    })
    .join('\n');

const modulePage = (name) => `Module:${name.replace(/\.lua$/, '').replace(/__/g, '/')}`;

async function stepView(n) {
  const idx = await getJson('index.json');
  const meta = idx.steps.find((s) => s.n === n);
  if (!meta) return (view.innerHTML = '<p>Unknown snapshot.</p>');
  view.innerHTML = `<p class="muted">Loading ${day(meta.date)}…</p>`;
  const step = await getJson(`steps/${n}.json`);
  const prevN = idx.steps.find((s) => s.n === n - 1);
  const nextN = idx.steps.find((s) => s.n === n + 1);
  view.innerHTML = `<div class="navs">
      ${prevN ? `<a class="btn" href="#/step/${n - 1}">← ${day(prevN.date)}</a>` : ''}
      <h2>${day(step.date)}</h2>
      ${nextN ? `<a class="btn" href="#/step/${n + 1}">${day(nextN.date)} →</a>` : ''}
      <a class="small" href="${GH}/compare/${step.prev}...${step.sha}">${step.prev.slice(0, 7)}…${step.sha.slice(0, 7)} on GitHub</a>
    </div>
    <p class="muted small">${esc(step.message)}</p>
    <div class="toolbar"><input type="search" id="q" placeholder="Filter entries by name or id">
      <label><input type="checkbox" id="noisy"> show daily data modules (GE prices, volumes…)</label></div>
    <div id="body"></div>`;
  const body = view.querySelector('#body');
  const q = view.querySelector('#q');
  const noisy = view.querySelector('#noisy');
  const render = () => {
    const query = q.value.trim().toLowerCase();
    const parts = [];
    for (const [id, d] of Object.entries(step.datasets).sort()) if (shown(gameOf(id))) parts.push(datasetSection(id, d, query));
    for (const [game, list] of Object.entries(step.templates)) {
      if (!shown(game)) continue;
      const rows = list
        .filter((t) => !query || t.name.toLowerCase().includes(query))
        .map(
          (t) => `<details><summary>${esc(t.name)} ${countChips({ a: t.counts.added, r: t.counts.removed })}</summary>
          ${t.added.map((r) => `<div class="entity"><b class="a">+</b><div class="body">${value(r)}</div></div>`).join('')}
          ${t.removed.map((r) => `<div class="entity"><b class="r">−</b><div class="body">${value(r)}</div></div>`).join('')}</details>`,
        )
        .join('');
      if (rows) parts.push(`<section class="dataset"><h3>${game} templates <span class="chip">${num(list.length)}</span></h3>${rows}</section>`);
    }
    for (const [game, list] of Object.entries(step.modules)) {
      if (!shown(game)) continue;
      const rows = list
        .filter((m) => (noisy.checked || !m.noisy) && (!query || m.name.toLowerCase().includes(query)))
        .map(
          (m, i) => `<details data-game="${game}" data-i="${list.indexOf(m)}"><summary>${esc(m.name)} ${m.status === 'A' ? '<b class="a">new</b>' : m.status === 'D' ? '<b class="r">deleted</b>' : ''}
            ${countChips({ a: m.adds, r: m.dels })} <a class="small" href="${wikiPage(game, modulePage(m.name))}" target="_blank" rel="noopener">wiki</a></summary></details>`,
        )
        .join('');
      const hidden = list.filter((m) => m.noisy).length;
      if (rows || hidden)
        parts.push(`<section class="dataset"><h3>${game} modules <span class="chip">${num(list.length)}</span>
          ${hidden && !noisy.checked ? `<span class="muted small">${num(hidden)} daily data modules hidden</span>` : ''}</h3>${rows}</section>`);
    }
    body.innerHTML = parts.join('') || '<p class="muted">Nothing for this game in this snapshot.</p>';
  };
  // Patches are rendered when opened: a step can carry megabytes of them.
  body.addEventListener(
    'toggle',
    (e) => {
      const d = e.target;
      if (!d.open || !d.dataset.game || d.querySelector('pre')) return;
      const m = step.modules[d.dataset.game][Number(d.dataset.i)];
      d.insertAdjacentHTML(
        'beforeend',
        m.patch
          ? `<pre class="patch">${patchHtml(m.patch)}</pre>${m.truncated ? '<p class="muted small">Patch truncated.</p>' : ''}`
          : `<p class="muted small">No patch stored (whole file ${m.status === 'A' ? 'added' : 'deleted'}).</p>`,
      );
    },
    true,
  );
  q.addEventListener('input', render);
  noisy.addEventListener('change', render);
  render();
}

// ---------- browse ----------
async function browse(game, ds) {
  const idx = await getJson('index.json');
  const sets = idx.datasets.filter((d) => shown(d.game));
  if (!game || !ds || !shown(game)) {
    const first = sets.find((d) => d.name === 'items') ?? sets[0];
    location.replace(`#/browse/${first.game}/${first.name}`);
    return;
  }
  const list = ['osrs', 'rs3']
    .filter(shown)
    .map(
      (g) =>
        `<div class="game">${g}</div>` +
        sets
          .filter((d) => d.game === g)
          .map((d) => `<a href="#/browse/${g}/${d.name}" class="${g === game && d.name === ds ? 'active' : ''}">${esc(d.name)}<span>${num(d.count)}</span></a>`)
          .join(''),
    )
    .join('');
  view.innerHTML = `<div class="browse"><nav class="dslist">${list}</nav><div>
    <div class="toolbar"><input type="search" id="q" placeholder="Search ${esc(ds)} by name, alias or id" autofocus><span id="count" class="muted small"></span></div>
    <div class="rows" id="rows"><p class="muted">Loading ${esc(game)}/${esc(ds)}…</p></div></div></div>`;
  const rows = await getJson(`latest/${game}/${ds}.json`);
  const key = keyOf(ds);
  const entries = rows.map((r) => {
    const k = key(r);
    const label = labelOf(r, ds);
    return { r, k, label, hay: [label, k, ...(r.aliases ?? [])].join('\n').toLowerCase() };
  });
  const q = view.querySelector('#q');
  const out = view.querySelector('#rows');
  const count = view.querySelector('#count');
  const LIMIT = 400;
  const render = () => {
    const query = q.value.trim().toLowerCase();
    const hits = query ? entries.filter((e) => e.hay.includes(query)) : entries;
    count.textContent = `${num(hits.length)} of ${num(entries.length)}${hits.length > LIMIT ? `, showing ${LIMIT}` : ''}`;
    out.innerHTML = hits
      .slice(0, LIMIT)
      .map(
        (e) => `<a class="row" href="${entityHref(game, ds, e.k)}">${thumb(game, ds, e.r)}<span>${esc(e.label)}</span>
          <span class="sub">${esc(e.r.examine ?? e.r.location ?? e.r.date ?? e.k)}</span></a>`,
      )
      .join('');
  };
  q.addEventListener('input', render);
  render();
}

// ---------- entity ----------
async function entity(game, ds, key) {
  const idx = await getJson('index.json');
  view.innerHTML = `<p class="muted">Loading…</p>`;
  const [rows, history] = await Promise.all([
    getJson(`latest/${game}/${ds}.json`).catch(() => []),
    getJson(`history/${game}/${ds}.json`).catch(() => ({})),
  ]);
  const kf = keyOf(ds);
  const records = rows.filter((r) => kf(r) === key);
  const label = records[0] ? labelOf(records[0], ds) : key;
  const wikiTitle = records[0]?.wikiUrl ? null : (records[0]?.aliases?.[0] ?? records[0]?.name ?? records[0]?.title);
  const link = records[0]?.wikiUrl ?? (wikiTitle ? wikiPage(game, wikiTitle) : null);
  const cards = records
    .map(
      (r) => `<table class="fields"><colgroup><col style="width:22%"><col></colgroup>
      ${Object.entries(r)
        .map(([k, v]) => `<tr><th>${esc(k)}</th><td>${value(v)}</td></tr>`)
        .join('')}</table>`,
    )
    .join('<hr>');
  const steps = (history[key] ?? []).slice().reverse();
  view.innerHTML = `<p><a href="#/browse/${game}/${ds}">← ${esc(game)}/${esc(ds)}</a></p>
    <div class="card"><header class="navs">${thumb(game, ds, records[0])}<h2>${esc(label)}</h2><span class="key">${esc(key)}</span>
      ${link ? `<a href="${esc(link)}" target="_blank" rel="noopener">wiki</a>` : ''}
      ${records.length > 1 ? `<span class="muted small">${records.length} entries share this key</span>` : ''}</header>
      ${cards || '<p class="muted">Not in the latest snapshot (removed).</p>'}</div>
    <h3>History</h3><div id="hist">${steps.length ? '' : '<p class="muted">No changes recorded.</p>'}</div>`;
  const hist = view.querySelector('#hist');
  for (const n of steps) {
    const meta = idx.steps.find((s) => s.n === n);
    const el = document.createElement('div');
    el.className = 'dataset';
    el.innerHTML = `<h3><a href="#/step/${n}">${day(meta.date)}</a></h3><p class="muted small">Loading…</p>`;
    hist.append(el);
    getJson(`steps/${n}.json`).then((step) => {
      const d = step.datasets[`${game}/${ds}`];
      let html;
      if (!d || d.newDataset) html = '<p class="muted small">First snapshot of this dataset.</p>';
      else {
        const parts = [];
        for (const e of d.changed.filter((e) => e.key === key))
          parts.push(`<table class="fields"><colgroup><col style="width:22%"><col><col></colgroup>${fieldRows(e.fields)}</table>`);
        for (const e of d.added.filter((e) => e.key === key)) parts.push('<p><b class="a">Added</b></p>');
        for (const e of d.removed.filter((e) => e.key === key)) parts.push('<p><b class="r">Removed</b></p>');
        html = parts.join('') || `<p class="muted small">Changed, details not kept (large snapshot). <a href="#/step/${n}">See the snapshot</a>.</p>`;
      }
      el.querySelector('p').outerHTML = html;
    });
  }
}

// ---------- routing ----------
async function route() {
  const parts = location.hash.replace(/^#\/?/, '').split('/');
  const page = parts[0] || 'timeline';
  for (const a of document.querySelectorAll('header nav a')) a.classList.toggle('active', a.dataset.nav === (page === 'e' ? 'browse' : page === 'step' ? 'timeline' : page));
  try {
    if (page === 'step') await stepView(Number(parts[1]));
    else if (page === 'browse') await browse(parts[1], parts[2]);
    else if (page === 'e') await entity(parts[1], parts[2], decodeURIComponent(parts.slice(3).join('/')));
    else await timeline();
  } catch (e) {
    view.innerHTML = `<p class="r">Failed to load: ${esc(e.message)}</p>`;
  }
  view.focus({ preventScroll: true });
  window.scrollTo(0, 0);
}

gameSel.value = localStorage.getItem('game') ?? 'osrs';
gameSel.addEventListener('change', () => {
  localStorage.setItem('game', gameSel.value);
  route();
});
getJson('index.json').then((idx) => {
  document.getElementById('meta').innerHTML =
    `${num(idx.snapshots.length)} snapshots · latest <a href="${GH}/commit/${idx.head}">${day(idx.snapshots.at(-1).date)}</a>`;
});
window.addEventListener('hashchange', route);
route();
