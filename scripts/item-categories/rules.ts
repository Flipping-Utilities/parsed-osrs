/**
 * Rule combinators. A rule returns a short evidence string when it matches
 * (e.g. `navbox Potions › combat`) and `null` otherwise, so every category
 * membership carries its provenance into the audit.
 */
import { type CombatStyle, type ItemContext } from "./context";

export type Rule = (c: ItemContext) => string | null;

/**
 * Every navbox / clog tab a rule references, recorded at definition time so the
 * audit can list wiki structures no rule reads (independent of match order).
 */
export const referenced = {
  navboxes: new Set<string>(),
  /** Same names as `navboxes`, original case (wiki titles), for fetch-templates.ts. */
  navboxTitles: new Set<string>(),
  navboxPatterns: [] as RegExp[],
  clogTabs: new Set<string>(),
};

/** Item page is linked from navbox `name`, optionally only from groups whose path matches `path`. */
export function nav(name: string, path?: RegExp): Rule {
  const key = name.toLowerCase();
  referenced.navboxes.add(key);
  referenced.navboxTitles.add(name);
  return (c) => {
    const paths = c.navPaths.get(key);
    if (!paths) return null;
    if (!path) return `navbox ${name}`;
    const hit = paths.find((p) => path.test(p));
    return hit === undefined ? null : `navbox ${name} › ${hit || "(root)"}`;
  };
}

/** Item page is linked from any navbox whose name matches `re`. */
export function navNamed(re: RegExp, path?: RegExp): Rule {
  referenced.navboxPatterns.push(re);
  return (c) => {
    for (const [name, paths] of c.navPaths) {
      if (!re.test(name)) continue;
      if (!path) return `navbox ${name}`;
      const hit = paths.find((p) => path.test(p));
      if (hit !== undefined) return `navbox ${name} › ${hit}`;
    }
    return null;
  };
}

/** Item page transcludes template `name` (navbox on the page itself). */
export function onPage(name: string): Rule {
  const key = name.toLowerCase();
  return (c) => (c.templates.has(key) ? `template {{${name}}}` : null);
}

/** Collection log tab membership (Module:Collection log/data.json). */
export function clog(...tabs: string[]): Rule {
  const keys = tabs.map((t) => t.toLowerCase());
  for (const k of keys) referenced.clogTabs.add(k);
  return (c) => {
    const hit = c.clogTabs.find((t) => keys.includes(t.toLowerCase()));
    return hit ? `clog ${hit}` : null;
  };
}

export function clogSection(section: string): Rule {
  const key = section.toLowerCase();
  return (c) => (c.clogSections.has(key) ? `clog section ${section}` : null);
}

/** Explicit `[[Category:X]]` on the item page. */
export function wcat(name: string): Rule {
  const key = name.toLowerCase();
  return (c) => (c.categories.has(key) ? `category ${name}` : null);
}

export function slot(...slots: string[]): Rule {
  return (c) => (c.slot && slots.includes(c.slot) ? `slot ${c.slot}` : null);
}

export function style(...styles: CombatStyle[]): Rule {
  return (c) => (c.style && styles.includes(c.style) ? `style ${c.style}` : null);
}

export function made(skill: string): Rule {
  const key = skill.toLowerCase();
  return (c) => (c.madeWith.has(key) ? `recipe output (${skill})` : null);
}

export function used(skill: string): Rule {
  const key = skill.toLowerCase();
  return (c) => (c.usedIn.has(key) ? `recipe input (${skill})` : null);
}

export function gathered(skill: string): Rule {
  const key = skill.toLowerCase();
  return (c) => (c.gatheredWith.has(key) ? `gathered (${skill})` : null);
}

export function name(re: RegExp): Rule {
  return (c) => (re.test(c.item.name) ? `name ~ ${re.source}` : null);
}

export function option(...opts: string[]): Rule {
  return (c) => {
    const hit = c.item.options.find((o) => opts.includes(o));
    return hit ? `option ${hit}` : null;
  };
}

export function flag(label: string, fn: (c: ItemContext) => boolean): Rule {
  return (c) => (fn(c) ? label : null);
}

export function any(...rules: Rule[]): Rule {
  return (c) => {
    for (const r of rules) {
      const hit = r(c);
      if (hit) return hit;
    }
    return null;
  };
}

export function all(...rules: Rule[]): Rule {
  return (c) => {
    const hits: string[] = [];
    for (const r of rules) {
      const hit = r(c);
      if (!hit) return null;
      if (hit !== NEGATION) hits.push(hit);
    }
    return hits.join(" + ") || NEGATION;
  };
}

/** Evidence marker for a match made only of negations; `all` drops it from its join. */
export const NEGATION = "∅";

/** Negation; matches with the {@link NEGATION} marker. */
export function not(rule: Rule): Rule {
  return (c) => (rule(c) ? null : NEGATION);
}

/** `rule` unless any of `excluded` match. */
export function except(rule: Rule, ...excluded: Rule[]): Rule {
  return (c) => {
    const hit = rule(c);
    if (!hit) return null;
    return excluded.some((e) => e(c)) ? null : hit;
  };
}

export const equipped: Rule = flag("equipable", (c) => c.item.isEquipable);
export const weaponSlot = slot("weapon", "2h");
export const armourSlot = slot("head", "body", "legs", "hands", "feet", "cape", "shield");
