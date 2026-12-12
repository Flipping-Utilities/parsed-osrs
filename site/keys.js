// Entry keys and labels per dataset. Shared by the build (diffs, history) and the UI (browse, entity pages),
// so a key computed in the browser always matches the one in history/*.json.
const join2 = (...p) => p.map((v) => (v === undefined || v === null ? '' : String(v))).join('|');
const ids = (list) => (list ?? []).map((o) => o?.id).join('+');

const KEYS = {
  items: (r) => r.id ?? r.name,
  monsters: (r) => r.id ?? r.name,
  npcs: (r) => r.id ?? r.name,
  scenery: (r) => r.id ?? r.name,
  sets: (r) => r.id ?? r.name,
  spawns: (r) => join2(r.id ?? r.name, r.x, r.y, r.plane),
  news: (r) => r.pageId ?? r.title,
  recipes: (r) => r.name ?? join2(ids(r.outputs), ids(r.inputs), r.facility),
  'skill-resources': (r) => join2(r.name, r.skill),
};

export const keyOf = (dataset) => (r) => String((KEYS[dataset] ?? ((x) => x.name ?? x.title ?? x.id))(r) ?? '?');

export function labelOf(r, dataset) {
  if (dataset === 'recipes' && !r.name) {
    const out = (r.outputs ?? []).map((o) => o?.name ?? o?.id).join(', ');
    return `${out || '?'}${r.facility ? ` @ ${r.facility}` : ''}`;
  }
  return r.name ?? r.title ?? r.geName ?? String(r.id ?? '?');
}
