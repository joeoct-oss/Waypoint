//
//  page.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { L10n } from "@/l10n";

import type { Archive } from "../archive";
import { ancestors, moduleOf, type Entry } from "../entries";
import { signOf } from "../kinds";
import { DOCS_ROOT, pageHref } from "../links";
import type { Block, Crumb, DocPage, Heading, TopicSection } from "../model";
import { resolveBlocks } from "./blocks";
import { PageContext } from "./context";
import { plainText, resolveInline } from "./inline";
import { resolveBody } from "./sections";
import { resolveTopicSections } from "./topics";

const PAGE_HEADING = 2;

/** Returns every heading among some blocks, also those inside a note or a list. */
function headingsIn(blocks: Block[]): Extract<Block, { type: "heading" }>[] {
  return blocks.flatMap((block) => {
    switch (block.type) {
      case "heading":
        return [block];
      case "aside":
        return headingsIn(block.content);
      case "list":
        return block.items.flatMap(headingsIn);
      default:
        return [];
    }
  });
}

/** Returns the page's main headings, in the order the page shows them. */
function mainHeadings(body: Block[], sections: TopicSection[]): Heading[] {
  const own = headingsIn(body)
    .filter((heading) => heading.level === PAGE_HEADING)
    .map(({ text, anchor }) => ({ text, anchor }));
  const parameters = body
    .filter((block) => block.type === "parameters")
    .map((block) => ({ text: L10n.docs.parameters, anchor: block.anchor }));
  const lists = sections.map(({ kind, anchor }) => ({ text: L10n.docs[kind], anchor }));
  return [...own, ...parameters, ...lists];
}

/** Returns the breadcrumb of a page; with no row, that of the documentation's first page. */
export function trailOf(entry?: Entry): Crumb[] {
  const rows = entry ? [...ancestors(entry), entry] : [];
  return [
    { title: L10n.docs.title, href: `${DOCS_ROOT}/` },
    ...rows.map((row) => ({ title: row.title, href: pageHref(row.path) })),
  ];
}

/** Reads one page of the archive: a module, a guide, a symbol or a collection. */
export function resolvePage(archive: Archive, path: string): DocPage {
  const context = new PageContext(archive, path);
  const { raw } = context;
  const entry = archive.entries.get(path);
  if (!entry) throw context.fail("DocC's index has no row for it");
  const { metadata } = raw;
  const isSymbol = metadata.role === "symbol";
  const moduleTitle = moduleOf(entry).title;
  const abstract = resolveInline(raw.abstract ?? [], context);
  const body = resolveBody(context);
  const taken = new Set(headingsIn(body).map((heading) => heading.anchor));
  const sections = resolveTopicSections(context, taken);
  const platforms = metadata.platforms ?? [];
  const twin = archive.twins.get(path);
  return {
    path,
    href: pageHref(path),
    title: metadata.title,
    roleHeading: metadata.roleHeading ?? "",
    family: signOf(metadata.symbolKind).family,
    isSymbol,
    isArticle: metadata.role === "article",
    isModule: entry.parent === undefined,
    moduleTitle,
    abstract,
    abstractText: plainText(abstract),
    facts: isSymbol
      ? [moduleTitle, ...platforms.map((each) => `${each.name} ${each.introducedAt}+`)]
      : [],
    ...(raw.deprecationSummary
      ? { deprecation: resolveBlocks(raw.deprecationSummary, context) }
      : {}),
    body,
    sections,
    headings: mainHeadings(body, sections),
    trail: trailOf(entry),
    ...(twin ? { canonical: pageHref(twin) } : {}),
  };
}
