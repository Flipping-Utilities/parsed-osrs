/**
 * Wiki value coercion utilities for all extractors.
 * @packageDocumentation
 */

/**
 * Converts a wiki boolean value to a JavaScript boolean.
 *
 * Returns `true` ONLY for:
 * - `true` (boolean)
 * - `'Yes'` or `'yes'` (case-insensitive string)
 *
 * Returns `false` for everything else:
 * - `false`, `'No'`, `'no'`, `null`, `undefined`, `0`, empty string, etc.
 *
 * @param val - The value to coerce
 * @returns The coerced boolean value
 *
 * @example
 * ```typescript
 * wikiBool(true);        // true
 * wikiBool('Yes');       // true
 * wikiBool('yes');       // true
 * wikiBool('YES');       // true (case-insensitive)
 * wikiBool(false);       // false
 * wikiBool('No');        // false
 * wikiBool(null);        // false
 * wikiBool(undefined);   // false
 * wikiBool(0);          // false
 * wikiBool('');         // false
 * ```
 */
export function wikiBool(val: unknown, fallback = false): boolean {
  if (val === null || val === undefined || val === "") {
    return fallback;
  }
  if (val === true) {
    return true;
  }

  if (typeof val === "string") {
    const lower = val.toLowerCase();
    if (lower === "yes") {
      return true;
    }
  }

  return false;
}

/** A single decimal number with comma thousands separators: `1,000`, `-12,500.5`. */
const THOUSANDS_NUMBER = /^[+-]?\d{1,3}(?:,\d{3})+(?:\.\d+)?$/;

/** A single plain decimal number: `82`, `+82`, `-15`, `1.8`, `.5`. */
const PLAIN_NUMBER = /^[+-]?(?:\d+(?:\.\d*)?|\.\d+)$/;

/**
 * Parses one wiki number, strictly: a plain decimal (`'82'`, `'+82'`, `'-15'`,
 * `'0.5'`) or a thousands-separated one (`'1,000'`, `'12,500.5'`), surrounding
 * whitespace allowed. Returns `undefined` for anything else: empty strings,
 * lists (`'5, 10'`, `'2,3,4'`), units (`'1.5 kg'`), ranges, templates, text.
 *
 * Note that `'100,102'` has the thousands shape and reads as 100102; callers
 * whose field holds an id list must use {@link firstListNumber} instead.
 */
export function parseWikiNumber(val: unknown): number | undefined {
  if (typeof val === "number") return Number.isFinite(val) ? val : undefined;
  if (typeof val !== "string") return undefined;
  const s = val.trim();
  let n: number;
  if (THOUSANDS_NUMBER.test(s)) n = Number(s.replace(/,/g, ""));
  else if (PLAIN_NUMBER.test(s)) n = Number(s);
  else return undefined;
  return Number.isFinite(n) ? n : undefined;
}

/**
 * Reads the first element of a comma-separated list as a number, e.g. an
 * infobox `id = 1234,5678` → `1234`. No thousands-separator handling: in a
 * list field `'100,102'` is two ids. Empty, missing or non-numeric first
 * elements → `fallback`.
 */
export function firstListNumber(val: unknown, fallback = 0): number {
  if (val === null || val === undefined) return fallback;
  const first = String(val).split(",")[0].trim();
  if (first === "") return fallback;
  const n = Number(first);
  return Number.isFinite(n) ? n : fallback;
}

/**
 * Converts a wiki quantity (stock, cost, xp, level, weight, stat...) to a
 * number with fallback for invalid values.
 *
 * Handles:
 * - Numeric strings: `'+82'` → `82`, `'-15'` → `-15`, `'1.8'` → `1.8`, `' 7 '` → `7`
 * - Thousands separators: `'1,000'` → `1000`, `'12,500'` → `12500`
 * - Other comma values are lists; the first element wins: `'2,3,4'` → `2`,
 *   `'5, 10'` → `5`, `'1,2345'` → `1` (same as before thousands support)
 * - `null`/`undefined`/empty or whitespace-only string → `fallback`
 * - Invalid values (`NaN`, `Infinity`, text, units like `'1.5 kg'`) → `fallback`
 *
 * For id lists use {@link firstListNumber} / {@link wikiId}: an id value like
 * `'100,102'` must not be read as 100102.
 *
 * @param val - The value to coerce
 * @param fallback - The fallback value for invalid inputs (default: 0)
 * @returns The coerced number or fallback
 *
 * @example
 * ```typescript
 * wikiNumber('+82');          // 82
 * wikiNumber('1,000');        // 1000
 * wikiNumber('2,3,4');        // 2
 * wikiNumber(42);             // 42
 * wikiNumber(null);           // 0
 * wikiNumber('', 1);          // 1
 * wikiNumber('invalid');      // 0
 * ```
 */
export function wikiNumber(val: unknown, fallback = 0): number {
  if (val === null || val === undefined) {
    return fallback;
  }

  const parsed = parseWikiNumber(val);
  if (parsed !== undefined) return parsed;

  const strVal = String(val).trim();
  if (strVal === "") return fallback;

  if (strVal.includes(",")) {
    return firstListNumber(strVal, fallback);
  }

  // Anything else Number() accepts (e.g. "1e3"), as before.
  const result = Number(strVal);
  return Number.isFinite(result) ? result : fallback;
}

/**
 * Converts a wiki value to a clean string, stripping MediaWiki markup.
 *
 * Stripping rules:
 * - `[[link]]` → `link`
 * - `[[File:image.png|thumb|caption]]` → `` (removes file references entirely)
 * - `[[target|display text]]` → `display text` (uses display text)
 * - `''italic''` → `italic`
 * - `'''bold'''` → `bold`
 *
 * Returns empty string for `null`/`undefined`.
 * Trims whitespace.
 *
 * @param val - The value to coerce
 * @returns The cleaned string
 *
 * @example
 * ```typescript
 * wikiString('plain text');           // 'plain text'
 * wikiString('[[link]]');             // 'link'
 * wikiString('[[Target|Display]]');   // 'Display'
 * wikiString('[[File:image.png]]');   // ''
 * wikiString("''italic''");           // 'italic'
 * wikiString("'''bold'''");           // 'bold'
 * wikiString(null);                   // ''
 * wikiString(undefined);             // ''
 * ```
 */
export function wikiString(val: unknown): string {
  if (val === null || val === undefined) {
    return "";
  }

  let str = String(val);

  // Remove [[File:...]] references entirely, including captions holding a
  // nested [[link]] (one level), which used to leave a stray "]]" behind,
  // or a lone "[" / "]" ("Press [ to rotate").
  str = str.replace(/\[\[File:(?:\[\[[^\]]*\]\]|[^[\]]|\[(?!\[)|\](?!\]))*\]\]/gi, "");

  // Handle [[target|display text]] → display text
  // Handle [[link]] → link
  str = str.replace(/\[\[([^|\]]+)\|([^\]]+)\]\]/g, "$2");
  str = str.replace(/\[\[([^\]]+)\]\]/g, "$1");

  // Handle '''bold''' → bold. Must run before italic, or the italic pass
  // turns '''bold''' into 'bold'. Single apostrophes may appear inside
  // ("'''don't'''"), as may an italic run ("'''''both'''''").
  str = str.replace(/'''((?:[^'\n]|'(?!''))+)'''/g, "$1");

  // Handle ''italic'' → italic, again allowing single apostrophes inside
  // ("''He didn't see it.''").
  str = str.replace(/''((?:[^'\n]|'(?!'))+)''/g, "$1");

  return str.trim();
}

export function parseListValue(value: unknown): string[] {
  if (!value) return [];
  return String(value)
    .split(",")
    .map((v) => v.trim())
    .filter(Boolean);
}

/**
 * Prefix the OSRS wiki puts on infobox ids that no longer belong to the page's
 * entity (removed/historical versions), e.g. `|id = hist3217`. Jagex can reuse
 * such ids for a different entity later.
 */
const HIST_ID_PREFIX = /^hist\s*/i;

export interface WikiIdToken {
  id: number;
  historical: boolean;
}

/**
 * Parses a comma-separated infobox `id` value into positive integer ids,
 * flagging each `hist`-prefixed one individually.
 *
 * @example
 * ```typescript
 * parseWikiIds('7228,hist7219');  // [{ id: 7228, historical: false }, { id: 7219, historical: true }]
 * parseWikiIds('hist3217');       // [{ id: 3217, historical: true }]
 * parseWikiIds('No');             // []
 * ```
 */
export function parseWikiIds(val: unknown): WikiIdToken[] {
  if (val === null || val === undefined) return [];
  return String(val)
    .split(",")
    .map((s) => s.trim())
    .filter(Boolean)
    .flatMap((token) => {
      const historical = HIST_ID_PREFIX.test(token);
      const id = Number(token.replace(HIST_ID_PREFIX, ""));
      return Number.isInteger(id) && id > 0 ? [{ id, historical }] : [];
    });
}

/**
 * Resolves an infobox `id` value to the single id an extractor emits.
 *
 * - No `hist` token: identical to `firstListNumber(val)` (first id), not historical.
 * - Mixed current + `hist` ids: the first current id, not historical (the
 *   version still exists in game under that id).
 * - Only `hist` ids: the first one, flagged historical.
 */
export function wikiId(val: unknown): WikiIdToken {
  const tokens = parseWikiIds(val);
  if (!tokens.some((t) => t.historical)) {
    return { id: firstListNumber(val), historical: false };
  }
  const current = tokens.find((t) => !t.historical);
  return current ? { id: current.id, historical: false } : { id: tokens[0].id, historical: true };
}
