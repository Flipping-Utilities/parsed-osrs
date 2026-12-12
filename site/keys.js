// Entry keys and labels per dataset. Shared by the build (diffs, history) and the UI (browse, entity pages),
// so a key computed in the browser always matches the one in history/*.json.
const join2 = (...p) => p.map((v) => (v === undefined || v === null ? '' : String(v))).join('|');
// Item ids of a recipe side, sorted: the wiki can list the same inputs in another order.
const ids = (list) =>
  (list ?? [])
    .map((o) => o?.id)
    .sort((a, b) => Number(a) - Number(b))
    .join('+');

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

// `itemName(id)` (optional) resolves item ids to names; the build has none and falls back to ids.
export function labelOf(r, dataset, itemName = () => null) {
  if (dataset === 'recipes' && !r.name) {
    const out = (r.outputs ?? []).map((o) => itemName(o?.id) ?? o?.name ?? o?.id).join(', ');
    return `${out || '?'}${r.facility ? ` @ ${r.facility}` : ''}`;
  }
  return r.name ?? r.title ?? r.geName ?? String(r.id ?? '?');
}

// Label of an unnamed recipe from its key alone (changed entries carry no record).
export function recipeLabelFromKey(key, itemName = () => null) {
  const [out, , facility] = key.split('|');
  const names = (out ?? '')
    .split('+')
    .filter(Boolean)
    .map((id) => itemName(Number(id)) ?? id);
  return `${names.join(', ') || '?'}${facility ? ` @ ${facility}` : ''}`;
}
