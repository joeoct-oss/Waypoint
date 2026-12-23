//
//  entries.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import type { RawIndexNode, RawPage } from "./raw";

/** One row of DocC's index, and the page it leads to. */
export interface Entry {
  title: string;
  /** The page's address, without the slash at its end. */
  path: string;
  /** DocC's word for the page, such as class, article or module. */
  kind: string;
  /** The heading the row stands under; empty when there is none. */
  group: string;
  /** The row this one is inside; undefined for a module. */
  parent?: Entry;
  children: Entry[];
}

/** Returns the rows a row is inside, the module first. */
export function ancestors(entry: Entry): Entry[] {
  return entry.parent ? [...ancestors(entry.parent), entry.parent] : [];
}

/** Returns the module a row belongs to. */
export function moduleOf(entry: Entry): Entry {
  return entry.parent ? moduleOf(entry.parent) : entry;
}

/** Returns a row and every row inside it, in order. */
export function flat(entry: Entry): Entry[] {
  return [entry, ...entry.children.flatMap(flat)];
}

/** Returns the index's rows of one level, with the rows inside each. */
export function readEntries(
  nodes: RawIndexNode[],
  titles: Map<string, string>,
  parent?: Entry,
): Entry[] {
  const entries: Entry[] = [];
  let group = "";
  for (const node of nodes) {
    if (node.type === "groupMarker") {
      group = node.title;
    } else if (node.path) {
      const title = titles.get(node.path) ?? node.title;
      const entry: Entry = { title, path: node.path, kind: node.type, group, children: [] };
      if (parent) entry.parent = parent;
      entry.children = readEntries(node.children ?? [], titles, entry);
      entries.push(entry);
    }
  }
  return entries;
}

/**
 * Adds the row of a page that DocC's index leaves out, inside the page that lists it. The
 * index leaves out some members of extensions with constraints.
 */
export function addUnlistedEntry(
  path: string,
  pages: Map<string, RawPage>,
  entries: Map<string, Entry>,
): void {
  const page = pages.get(path)!;
  const above = page.references[page.hierarchy?.paths[0]?.at(-1) ?? ""]?.url ?? "";
  const parent = entries.get(above);
  if (!parent) {
    throw new Error(`${path}: neither it nor ${above}, which it is in, is in DocC's index`);
  }
  const sections = pages.get(above)?.topicSections ?? [];
  const section = sections.find((each) => each.identifiers.includes(page.identifier.url));
  const group = section?.title ?? "";
  const { title, symbolKind = "article" } = page.metadata;
  const entry: Entry = { title, path, kind: symbolKind, group, parent, children: [] };
  const last = parent.children.findLastIndex((row) => row.group === group);
  parent.children.splice(last < 0 ? parent.children.length : last + 1, 0, entry);
  entries.set(path, entry);
}
