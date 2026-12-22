/**
 * Small wikitext helpers for the item-category builder: navbox parsing, link
 * extraction and title normalisation. Everything here is pure.
 */
import { findTemplateEnd, parseTemplateFields } from "../../src/utils/brace-utils";

/** MediaWiki title normalisation: `_` → space, collapse spaces, first letter upper-cased. */
export function normTitle(raw: string): string {
  let t = raw.replace(/_/g, " ").replace(/\s+/g, " ").trim();
  const hash = t.indexOf("#");
  if (hash >= 0) t = t.slice(0, hash).trim();
  if (t.startsWith(":")) t = t.slice(1);
  return t.charAt(0).toUpperCase() + t.slice(1);
}

/** Strips `[[a|b]]` → `b`, `{{plink|a|txt=b}}` → `b`, html and bold/italics to readable text. */
export function plainText(raw: string): string {
  return raw
    .replace(
      /\{\{\s*plink[a-z]*\s*\|([^|}]+)(?:\|[^}]*?txt\s*=\s*([^|}]+))?[^}]*\}\}/gi,
      (_m, a, b) => (b ?? a).trim(),
    )
    .replace(/\[\[(?:[^\]|]*\|)?([^\]]*)\]\]/g, "$1")
    .replace(/\{\{[^}]*\}\}/g, "")
    .replace(/<[^>]+>/g, "")
    .replace(/'{2,}/g, "")
    .replace(/\s+/g, " ")
    .trim();
}

const LINK_TEMPLATE = /\{\{\s*(?:plink[pt]?|plinkp|ilink|plinkt)\s*\|\s*([^|}]+)/gi;
const WIKI_LINK = /\[\[\s*([^\]|]+)/g;
const SKIP_NS =
  /^(file|image|category|template|update|transcript|map|calculator|exchange|user|runescape|wp|rs|w):/i;

/** Every page linked from a chunk of wikitext (plink-family templates + `[[links]]`). */
export function extractLinks(text: string): string[] {
  const out = new Set<string>();
  for (const re of [LINK_TEMPLATE, WIKI_LINK]) {
    re.lastIndex = 0;
    let m: RegExpExecArray | null;
    while ((m = re.exec(text)) !== null) {
      const target = m[1].trim();
      if (!target || SKIP_NS.test(target)) continue;
      out.add(normTitle(target));
    }
  }
  return [...out];
}

/** Explicit `[[Category:X]]` tags written in a page's own wikitext. */
export function extractCategories(text: string): string[] {
  const out = new Set<string>();
  const re = /\[\[\s*Category\s*:\s*([^\]|]+)/gi;
  let m: RegExpExecArray | null;
  while ((m = re.exec(text)) !== null) out.add(normTitle(m[1]));
  return [...out];
}

/** Names of every template transcluded at any depth in a page. */
export function extractTemplateNames(text: string): string[] {
  const out = new Set<string>();
  const re = /\{\{\s*([^|{}\n#:]+?)\s*(?=[|}\n])/g;
  let m: RegExpExecArray | null;
  while ((m = re.exec(text)) !== null) out.add(normTitle(m[1]));
  return [...out];
}

export interface NavboxGroup {
  /** Group titles from the navbox root to this group, e.g. ["Bows", "Shortbows"]. */
  path: string[];
  /** Pages linked directly inside this group (not inside nested subgroups). */
  links: string[];
}

export interface Navbox {
  name: string;
  title: string;
  groups: NavboxGroup[];
}

/** Finds `{{Navbox ...}}` blocks at the top level of `text`, returning [start, end) ranges. */
function findNavboxBlocks(text: string): Array<[number, number]> {
  const out: Array<[number, number]> = [];
  const re = /\{\{\s*Navbox\s*\|/gi;
  let m: RegExpExecArray | null;
  while ((m = re.exec(text)) !== null) {
    const end = findTemplateEnd(text, m.index);
    if (end === -1) break;
    out.push([m.index, end]);
    re.lastIndex = end;
  }
  return out;
}

function parseNavboxBody(
  block: string,
  prefix: string[],
  groups: NavboxGroup[],
): Record<string, string> {
  // block = "{{Navbox|...}}"
  const fields = parseTemplateFields(block.slice(2, -2).replace(/^\s*Navbox\s*\|/i, ""));
  const groupKeys = Object.keys(fields)
    .map((k) => /^group(\d+)$/.exec(k))
    .filter((m): m is RegExpExecArray => m !== null)
    .map((m) => Number(m[1]))
    .sort((a, b) => a - b);
  for (const n of groupKeys) {
    const raw = fields[`group${n}`] ?? "";
    const title = plainText(fields[`gtitle${n}`] ?? "");
    const path = title ? [...prefix, title] : prefix;
    const nested = findNavboxBlocks(raw);
    let direct = raw;
    for (const [s, e] of nested.toReversed()) {
      parseNavboxBody(raw.slice(s, e), path, groups);
      direct = direct.slice(0, s) + direct.slice(e);
    }
    const links = extractLinks(direct);
    if (links.length > 0) groups.push({ path, links });
  }
  return fields;
}

/** Parses a `{{Navbox}}` template source (Template:X) into its grouped link lists. */
export function parseNavbox(name: string, source: string): Navbox | null {
  const clean = source.replace(/<noinclude>[\s\S]*?<\/noinclude>/gi, "");
  const blocks = findNavboxBlocks(clean);
  if (blocks.length === 0) return null;
  const groups: NavboxGroup[] = [];
  const [s, e] = blocks[0];
  const fields = parseNavboxBody(clean.slice(s, e), [], groups);
  return { name, title: plainText(fields.title ?? name), groups };
}
