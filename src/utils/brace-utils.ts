/**
 * Utility functions for finding template boundaries using brace depth tracking.
 * @module brace-utils
 */

/**
 * Normalises a template name the way MediaWiki resolves it: surrounding
 * whitespace dropped, `_` and runs of spaces collapsed to one space, and the
 * first letter case-insensitive (the rest of the name stays case-sensitive).
 *
 * @example
 * ```typescript
 * normalizeTemplateName(" quest_details ") // "Quest details"
 * ```
 */
export function normalizeTemplateName(name: string): string {
  const s = name.replace(/[_\s]+/g, " ").trim();
  return s.charAt(0).toUpperCase() + s.slice(1);
}

/** Whether two template names refer to the same template (see {@link normalizeTemplateName}). */
export function templateNamesMatch(a: string, b: string): boolean {
  return normalizeTemplateName(a) === normalizeTemplateName(b);
}

/**
 * Markup whose contents never contribute template syntax: comments,
 * `<nowiki>`, `<pre>` and `<ref>` bodies (a `|` or `}}` inside them must not
 * split or close the surrounding template).
 */
const OPAQUE_REGIONS: Array<[RegExp, (m: RegExpExecArray) => RegExp]> = [
  [/<!--/y, () => /-->/g],
  [/<nowiki\s*>/iy, () => /<\/nowiki\s*>/gi],
  [/<pre\b[^>]*>/iy, () => /<\/pre\s*>/gi],
];

/**
 * If an opaque region (comment, `<nowiki>`, `<pre>`, `<ref>`) starts at `i`,
 * returns the index just after it; otherwise -1. An unterminated region runs to
 * the end of the text, like MediaWiki does for comments.
 */
function skipOpaque(text: string, i: number): number {
  if (text[i] !== "<") return -1;
  for (const [open, close] of OPAQUE_REGIONS) {
    open.lastIndex = i;
    const m = open.exec(text);
    if (!m) continue;
    const closeRe = close(m);
    closeRe.lastIndex = i + m[0].length;
    const c = closeRe.exec(text);
    return c ? c.index + c[0].length : text.length;
  }
  // <ref name="x" /> (self-closing) or <ref ...>...</ref>
  const ref = /<ref\b[^>]*?(\/?)>/iy;
  ref.lastIndex = i;
  const r = ref.exec(text);
  if (r) {
    if (r[1] === "/") return i + r[0].length;
    const close = /<\/ref\s*>/gi;
    close.lastIndex = i + r[0].length;
    const c = close.exec(text);
    return c ? c.index + c[0].length : text.length;
  }
  return -1;
}

/**
 * Finds the end index of a template by tracking brace depth.
 *
 * Scans from startOffset, opening on '{{' (template) or '{{{' (template
 * parameter) and closing on the matching '}}' / '}}}'. Returns the index AFTER
 * the closing braces when depth returns to 0. Handles nested templates
 * correctly: '{{outer {{inner}} text}}' closes inner first, and
 * '{{outer|{{{1}}}}}' consumes all five closing braces. Braces inside
 * comments, `<nowiki>`, `<pre>` and `<ref>` are ignored.
 *
 * @param text - The text to scan
 * @param startOffset - Starting position (default 0)
 * @returns Index after closing '}}', or -1 if no matching close found
 *
 * @example
 * ```typescript
 * const text = '{{outer {{inner}} text}}';
 * const end = findTemplateEnd(text, 0); // returns text.length
 * ```
 */
export function findTemplateEnd(text: string, startOffset = 0): number {
  // Each entry is the width of an open construct: 2 = template, 3 = parameter.
  const stack: number[] = [];
  let i = startOffset;
  const len = text.length;

  while (i < len) {
    const skip = skipOpaque(text, i);
    if (skip !== -1) {
      i = skip;
      continue;
    }
    if (text[i] === "{" && text[i + 1] === "{") {
      const width = text[i + 2] === "{" ? 3 : 2;
      stack.push(width);
      i += width;
    } else if (text[i] === "}" && text[i + 1] === "}" && stack.length) {
      const top = stack[stack.length - 1];
      const width = top === 3 && text[i + 2] === "}" ? 3 : 2;
      stack.pop();
      i += width;
      if (stack.length === 0) {
        return i;
      }
    } else {
      i++;
    }
  }

  return -1;
}

/** A template occurrence found by {@link findTemplates}. */
export interface TemplateMatch {
  /** The template name as written (trimmed). */
  name: string;
  /** Everything between the name's `|` and the closing `}}`; `""` for `{{Name}}`. */
  body: string;
  /** Whether the template has a `|` after its name. */
  hasParams: boolean;
  /** Index of the opening `{{`. */
  start: number;
  /** Index just after the closing `}}`. */
  end: number;
}

/**
 * Lists the outermost templates of `text` whose name satisfies `accept`
 * (called with the raw name). Nested templates inside an accepted one are not
 * returned; templates inside comments / `<nowiki>` are ignored, and
 * `{{{params}}}` are never treated as templates.
 */
export function listTemplates(
  text: string,
  accept: (rawName: string) => boolean = () => true,
): TemplateMatch[] {
  const results: TemplateMatch[] = [];
  const len = text.length;
  let i = 0;
  while (i < len) {
    const skip = skipOpaque(text, i);
    if (skip !== -1) {
      i = skip;
      continue;
    }
    if (text[i] !== "{" || text[i + 1] !== "{") {
      i++;
      continue;
    }
    if (text[i + 2] === "{") {
      // Template parameter `{{{x}}}`: step over its braces, not into a template.
      i += 3;
      continue;
    }
    const nameMatch = /\{\{([^{}|]*)(\||\}\})/y;
    nameMatch.lastIndex = i;
    const m = nameMatch.exec(text);
    if (!m || !accept(m[1])) {
      i += 2;
      continue;
    }
    const end = findTemplateEnd(text, i);
    if (end === -1) break;
    const hasParams = m[2] === "|";
    results.push({
      name: m[1].trim(),
      body: hasParams ? text.slice(i + m[0].length, end - 2) : "",
      hasParams,
      start: i,
      end,
    });
    i = end;
  }
  return results;
}

/**
 * Finds every `{{templateName ...}}` occurrence (with or without params),
 * matching names like MediaWiki does: first letter case-insensitive and `_`
 * equal to a space. See {@link listTemplates}.
 *
 * `ignoreCase` compares the whole name case-insensitively, for callers that
 * only know a lower-cased name (wtf_wikipedia lower-cases template names).
 */
export function findTemplates(
  text: string,
  templateName: string,
  options: { ignoreCase?: boolean } = {},
): TemplateMatch[] {
  const norm = (n: string) =>
    options.ignoreCase ? normalizeTemplateName(n).toLowerCase() : normalizeTemplateName(n);
  const wanted = norm(templateName);
  return listTemplates(text, (name) => norm(name) === wanted);
}

/** Whether the text uses the template (with or without params). */
export function hasTemplate(text: string, templateName: string): boolean {
  return findTemplates(text, templateName).length > 0;
}

/**
 * Extracts all template bodies for a given template name.
 *
 * Finds all occurrences of `{{templateName|...}}` blocks and returns
 * the raw template body strings (content between the outer braces).
 *
 * Tolerates optional whitespace (including newlines) between the template
 * name and the leading pipe, so multi-line templates such as
 * `{{Quest details\n|start = ...\n}}` are matched alongside the single-line
 * `{{Update|date=...}}` form. Names match like MediaWiki (first letter
 * case-insensitive, `_` == space). Param-less uses (`{{Name}}`) are skipped.
 *
 * @param text - The text to search
 * @param templateName - The name of the template to find
 * @returns Array of template body strings (without {{ and }})
 *
 * @example
 * ```typescript
 * const text = '{{Infobox|item}}{{Infobox|weapon}}';
 * const bodies = extractTemplate(text, 'Infobox');
 * // bodies === ['item', 'weapon']
 * ```
 */
export function extractTemplate(text: string, templateName: string): string[] {
  return findTemplates(text, templateName)
    .filter((t) => t.hasParams)
    .map((t) => t.body);
}

/**
 * Splits a template body into top-level `|`-delimited parameters, respecting
 * nested `{{...}}`, `{{{...}}}` and `[[...]]` regions, `{| tables |}`,
 * comments, `<ref>`, `<nowiki>` and `<pre>`, so pipes inside them don't break
 * the split.
 *
 * @param body - Template body without the surrounding `{{ }}`
 * @returns Array of raw param chunks (e.g. `key = value` strings)
 *
 * @example
 * ```typescript
 * splitTemplateParams('start = A | items = [[Egg]] | note = {{SCP|X|1}}');
 * // ['start = A ', ' items = [[Egg]] ', ' note = {{SCP|X|1}}']
 * ```
 */
export function splitTemplateParams(body: string): string[] {
  const parts: string[] = [];
  let start = 0;
  scanTopLevel(body, (i) => {
    if (body[i] === "|") {
      parts.push(body.slice(start, i));
      start = i + 1;
    }
  });
  parts.push(body.slice(start));
  return parts;
}

/**
 * Walks `text`, calling `onTopLevel(i)` for every character that sits outside
 * nested templates, links, tables and opaque regions.
 */
function scanTopLevel(text: string, onTopLevel: (i: number) => void): void {
  let depth = 0;
  let tableDepth = 0;
  const atLineStart = (i: number) => {
    let j = i - 1;
    while (j >= 0 && (text[j] === " " || text[j] === "\t")) j--;
    return j < 0 || text[j] === "\n";
  };
  for (let i = 0; i < text.length; i++) {
    const skip = skipOpaque(text, i);
    if (skip !== -1) {
      i = skip - 1;
      continue;
    }
    const c = text[i];
    const c2 = text[i + 1];
    if ((c === "{" && c2 === "{") || (c === "[" && c2 === "[")) {
      depth++;
      i++;
    } else if ((c === "}" && c2 === "}") || (c === "]" && c2 === "]")) {
      depth = Math.max(0, depth - 1);
      i++;
    } else if (depth === 0 && c === "{" && c2 === "|" && atLineStart(i)) {
      tableDepth++;
      i++;
    } else if (depth === 0 && tableDepth > 0 && c === "|" && c2 === "}" && atLineStart(i)) {
      tableDepth--;
      i++;
    } else if (depth === 0 && tableDepth === 0) {
      onTopLevel(i);
    }
  }
}

/** Index of the first `=` outside nested templates/links, or -1. */
function topLevelEquals(part: string): number {
  let found = -1;
  scanTopLevel(part, (i) => {
    if (found === -1 && part[i] === "=") found = i;
  });
  return found;
}

/**
 * Parses a raw template body into a lower-cased key → value map.
 *
 * Uses {@link splitTemplateParams} so nested templates and links inside values
 * are preserved. Values have HTML comments removed (MediaWiki never renders
 * them) and are trimmed, but are otherwise returned verbatim (callers can apply
 * {@link wikiString} / bullet-list parsing as needed). Positional
 * params (no top-level `=`) are numbered like MediaWiki does ("1", "2", ...);
 * an explicit named param wins over a positional one with the same number.
 *
 * @param body - Template body without the surrounding `{{ }}`
 * @returns Map of lower-cased key → raw value
 */
export function parseTemplateFields(body: string): Record<string, string> {
  const params: Record<string, string> = {};
  const named = new Set<string>();
  let position = 0;
  for (const part of splitTemplateParams(body)) {
    const eq = topLevelEquals(part);
    if (eq === -1) {
      position++;
      const key = String(position);
      if (!named.has(key)) params[key] = stripComments(part).trim();
      continue;
    }
    const key = stripComments(part.slice(0, eq)).trim().toLowerCase();
    const value = stripComments(part.slice(eq + 1)).trim();
    if (key) {
      params[key] = value;
      named.add(key);
    }
  }
  return params;
}

/** Removes `<!-- -->` comments (an unterminated one runs to the end). */
export function stripComments(text: string): string {
  return text.includes("<!--") ? text.replace(/<!--[\s\S]*?(?:-->|$)/g, "") : text;
}

/**
 * Positional (unnamed) params of a template body, in order and trimmed.
 * Convenience over {@link parseTemplateFields} for templates whose params
 * are lists, such as `{{LocLine}}` coordinates.
 */
export function positionalParams(body: string): string[] {
  return splitTemplateParams(body)
    .filter((part) => topLevelEquals(part) === -1)
    .map((part) => part.trim());
}

/**
 * Renders a raw param value to plain-ish wikitext for values wtf_wikipedia
 * drops: comments are removed and every template is replaced by its
 * positional params joined by spaces (`{{Mes|You destroy it.}}` -> `You
 * destroy it.`, `{{SCP|Ranged|40}}` -> `Ranged 40`, `{{Null name}}` -> ``).
 * Links and other markup are kept for the caller's usual coercion.
 */
export function flattenTemplates(raw: string): string {
  let out = "";
  let last = 0;
  for (const t of listTemplates(raw)) {
    out += raw.slice(last, t.start);
    out += positionalParams(t.body).map(flattenTemplates).filter(Boolean).join(" ");
    last = t.end;
  }
  out += raw.slice(last);
  return stripComments(out).trim();
}

/**
 * Replaces every outermost `{{templateName ...}}` (see {@link findTemplates})
 * with `render(match)`. Brace-aware, so values with nested templates are
 * replaced whole instead of being cut at the first `}`.
 */
export function replaceTemplates(
  text: string,
  templateName: string,
  render: (match: TemplateMatch) => string,
  options: { ignoreCase?: boolean } = {},
): string {
  const matches = findTemplates(text, templateName, options);
  if (!matches.length) return text;
  let out = "";
  let last = 0;
  for (const m of matches) {
    out += text.slice(last, m.start) + render(m);
    last = m.end;
  }
  return out + text.slice(last);
}
