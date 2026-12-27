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
import type { Crumb, DocPage } from "../model";
import { Anchors } from "./anchors";
import { resolveBlocks } from "./blocks";
import { PageContext } from "./context";
import { headingsIn, mainHeadings } from "./headings";
import { plainText, resolveInline } from "./inline";
import { resolveBody } from "./sections";
import { resolveTopicSections } from "./topics";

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
  const blocks = resolveBody(context);
  const anchors = new Anchors(headingsIn(blocks).map((heading) => heading.anchor));
  const body = blocks.map((block) =>
    block.type === "parameters" ? { ...block, anchor: anchors.take(block.anchor) } : block,
  );
  const sections = resolveTopicSections(context, anchors);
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
