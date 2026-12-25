//
//  archive.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { existsSync, globSync, readFileSync } from "node:fs";
import path from "node:path";

import { addUnlistedEntry, flat, readEntries, type Entry } from "./entries";
import { DOCS_ROOT } from "./links";
import type { RawIndex, RawPage } from "./raw";
import { findTwins } from "./twins";

/** The package's documentation, as DocC built it. */
export interface Archive {
  /** Each page's data, by its address without the slash at its end. */
  pages: Map<string, RawPage>;
  /** The modules' rows, in the index's order. */
  modules: Entry[];
  /** Every row, by its page's address. */
  entries: Map<string, Entry>;
  /** For each page that only shows another module's symbol again, the symbol's own page. */
  twins: Map<string, string>;
}

/** Where scripts/build-docs.sh leaves the archive; WAYPOINT_DOCS_ARCHIVE names another. */
const defaultFolder = "../.build/docs-work/Waypoint.doccarchive";

function readJSON<Shape>(file: string): Shape {
  return JSON.parse(readFileSync(file, "utf8")) as Shape;
}

function readPages(folder: string): Map<string, RawPage> {
  const data = path.join(folder, "data");
  const pages = new Map<string, RawPage>();
  for (const file of globSync("documentation/**/*.json", { cwd: data }).sort()) {
    pages.set("/" + file.replace(/\.json$/, ""), readJSON<RawPage>(path.join(data, file)));
  }
  return pages;
}

/** Reads an archive: its pages, and its index as rows that know what they are inside. */
export function readArchive(folder: string): Archive {
  if (!existsSync(path.join(folder, "index", "index.json"))) {
    throw new Error(`${folder} holds no DocC archive: run scripts/build-docs.sh first`);
  }
  const pages = readPages(folder);
  const titles = new Map([...pages].map(([address, page]) => [address, page.metadata.title]));
  const index = readJSON<RawIndex>(path.join(folder, "index", "index.json"));
  const root = index.interfaceLanguages.swift.find((node) => node.path === DOCS_ROOT);
  const modules = readEntries(root?.children ?? [], titles);
  if (modules.length === 0) {
    throw new Error(`${folder}: DocC's index names no module under ${DOCS_ROOT}`);
  }
  // A symbol can stand under two headings; its first row is the one its page marks.
  const entries = new Map<string, Entry>();
  for (const entry of modules.flatMap(flat)) {
    if (!entries.has(entry.path)) entries.set(entry.path, entry);
  }
  for (const address of pages.keys()) {
    if (!entries.has(address)) addUnlistedEntry(address, pages, entries);
  }
  return { pages, modules, entries, twins: findTwins(pages, modules) };
}

let loaded: Archive | undefined;

/** Returns the archive the site is built from, read once. */
export function loadArchive(): Archive {
  loaded ??= readArchive(path.resolve(process.env.WAYPOINT_DOCS_ARCHIVE ?? defaultFolder));
  return loaded;
}
