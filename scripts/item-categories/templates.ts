/**
 * Template (ns 10) sources for the item-category builder.
 *
 * The scraper DB holds mainspace pages only, so navbox `Template:` wikitext
 * comes from a local cache written by `npm run fetch:templates`
 * (fetch-templates.ts). A Special:Export XML (`WIKI_EXPORT_XML`) is still
 * accepted as an explicit alternative. With neither, the build fails: without
 * navboxes most sector rules silently match nothing.
 */
import { existsSync, readFileSync } from "node:fs";
import path from "node:path";

import { normTitle } from "./wikitext";

const ROOT = path.resolve(__dirname, "../..");

/** Revid-keyed cache of template wikitext written by fetch-templates.ts. */
export const TEMPLATE_CACHE =
  process.env.TEMPLATE_CACHE ?? path.join(ROOT, "output", "item-categories", "templates.json");

export interface CachedTemplate {
  /** Title without the `Template:` prefix. */
  title: string;
  pageid: number;
  revid: number;
  /** Whether the source is a `{{Navbox}}`; only navbox sources are kept. */
  navbox: boolean;
  text?: string;
}

export interface TemplateCache {
  wiki: string;
  fetchedAt: string;
  /**
   * {@link NAVBOX_DETECTOR} version the `navbox` flags were computed with
   * (absent = 1). Non-navbox entries keep no text, so they are re-downloaded
   * when the detector changes.
   */
  detector?: number;
  /** Keyed by page id. */
  templates: Record<string, CachedTemplate>;
}

/** Bump when {@link isNavboxSource} accepts more sources. */
export const NAVBOX_DETECTOR = 2;

/**
 * Same test the builder applies before parsing a template as a navbox.
 * Leading comments and `<noinclude>` blocks (documentation, categories) are
 * ignored, like {@link parseNavbox} does.
 */
export function isNavboxSource(text: string): boolean {
  const body = text
    .replace(/<!--[\s\S]*?(?:-->|$)/g, "")
    .replace(/<noinclude>[\s\S]*?<\/noinclude>/gi, "");
  return /^\s*\{\{\s*Navbox/i.test(body);
}

export function readTemplateCache(file = TEMPLATE_CACHE): TemplateCache | null {
  if (!existsSync(file)) return null;
  return JSON.parse(readFileSync(file, "utf8")) as TemplateCache;
}

/**
 * Pages whose cached revision differs from the live one (or that were never
 * fetched), plus non-navbox entries judged by an older {@link NAVBOX_DETECTOR},
 * and so need their content (re)downloaded.
 */
export function staleTemplates(
  cache: TemplateCache | null,
  live: Array<{ pageid: number; revid: number }>,
): number[] {
  const oldDetector = (cache?.detector ?? 1) < NAVBOX_DETECTOR;
  return live
    .filter((p) => {
      const prev = cache?.templates[String(p.pageid)];
      return prev?.revid !== p.revid || (oldDetector && !prev.navbox);
    })
    .map((p) => p.pageid);
}

/** Template name (no prefix, normalised) → wikitext, from the cache. */
export function templatesFromCache(cache: TemplateCache): Map<string, string> {
  const out = new Map<string, string>();
  for (const t of Object.values(cache.templates)) {
    if (t.navbox && t.text !== undefined) out.set(normTitle(t.title), t.text);
  }
  return out;
}

/** Template name → wikitext from a Special:Export XML dump (ns 10 pages only). */
export function templatesFromExportXml(xml: string): Map<string, string> {
  const out = new Map<string, string>();
  const pageRe = /<page>([\s\S]*?)<\/page>/g;
  let m: RegExpExecArray | null;
  while ((m = pageRe.exec(xml)) !== null) {
    const body = m[1];
    if (!/<ns>10<\/ns>/.test(body)) continue;
    const title = /<title>([^<]+)<\/title>/.exec(body)?.[1];
    const text = /<text[^>]*>([\s\S]*?)<\/text>/.exec(body)?.[1];
    if (!title || text === undefined) continue;
    out.set(normTitle(decodeXml(title).replace(/^Template:/, "")), decodeXml(text));
  }
  return out;
}

function decodeXml(s: string): string {
  return s
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&#039;/g, "'")
    .replace(/&amp;/g, "&");
}

/**
 * Loads template sources: `WIKI_EXPORT_XML` when set, otherwise the
 * fetch-templates cache. Throws when the chosen source yields no navbox.
 * Pass `xmlFile = ""` to ignore the environment variable.
 */
export function loadTemplateSources(
  cacheFile = TEMPLATE_CACHE,
  xmlFile = process.env.WIKI_EXPORT_XML,
): { templates: Map<string, string>; origin: string } {
  if (xmlFile) {
    if (!existsSync(xmlFile)) throw new Error(`WIKI_EXPORT_XML=${xmlFile} does not exist`);
    const templates = templatesFromExportXml(readFileSync(xmlFile, "utf8"));
    if (![...templates.values()].some(isNavboxSource)) {
      throw new Error(`WIKI_EXPORT_XML=${xmlFile} holds no navbox Template: pages`);
    }
    return { templates, origin: xmlFile };
  }
  const cache = readTemplateCache(cacheFile);
  if (!cache) {
    throw new Error(
      `No template source: ${cacheFile} is missing. Run \`npm run fetch:templates\` first ` +
        `(or point WIKI_EXPORT_XML at a Special:Export dump).`,
    );
  }
  const templates = templatesFromCache(cache);
  if (templates.size === 0) {
    throw new Error(`${cacheFile} holds no navbox sources; re-run \`npm run fetch:templates\``);
  }
  return { templates, origin: `${cacheFile} (fetched ${cache.fetchedAt})` };
}
