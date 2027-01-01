//
//  filter.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/**
 * The navigator's filter. It reads every page's name from /documentation/filter.json the
 * first time it is used, and shows the pages whose name holds what was typed in place of the
 * navigator's tree.
 */

import type { FilterPage } from "@/docc/filter-list";

import { hasDrawer, setDrawer } from "./drawer";

const MOST_RESULTS = 60;

const find = <Kind extends HTMLElement>(name: string) =>
  document.querySelector<Kind>(`[data-${name}]`);
const input = find<HTMLInputElement>("filter-input");
const tree = find("navigator-tree");
const results = find("filter-results");
const empty = find("filter-empty");
const emptyTitle = find("filter-empty-title");
const status = find("filter-status");

let pages: Promise<FilterPage[]> | undefined;

async function fetchPages(): Promise<FilterPage[]> {
  const reply = await fetch("/documentation/filter.json");
  if (!reply.ok) throw new Error(`The list of pages answered ${reply.status}.`);
  return reply.json();
}

/** Returns the list of pages, read once. A read that fails is tried again the next time. */
function loadPages(): Promise<FilterPage[]> {
  pages ??= fetchPages().catch((error: unknown) => {
    pages = undefined;
    throw error;
  });
  return pages;
}

/** Returns a row of the list of results: a copy of the row the page drew for the sign's kind. */
function resultRow(page: FilterPage): Node {
  const template = document.querySelector<HTMLTemplateElement>(
    `[data-filter-row="${page.family}"]`,
  );
  const row = template!.content.cloneNode(true) as DocumentFragment;
  row.querySelector("a")!.href = page.href;
  row.querySelector("[data-title]")!.textContent = page.title;
  row.querySelector("[data-inside]")!.textContent = page.inside;
  if (page.letter) row.querySelector("[aria-hidden]")!.textContent = page.letter;
  return row;
}

/** Returns the pages a query finds: names that start with it first, then names that hold it. */
function matches(all: FilterPage[], query: string): FilterPage[] {
  const places = all.map((page) => ({ page, at: page.title.toLowerCase().indexOf(query) }));
  const starts = places.filter((place) => place.at === 0);
  const holds = places.filter((place) => place.at > 0);
  return [...starts, ...holds].map((place) => place.page);
}

/** Shows the navigator's tree, and nothing of a filter. */
function showTree(): void {
  if (tree) tree.hidden = false;
  if (results) results.hidden = true;
  if (empty) empty.hidden = true;
  if (status) status.textContent = "";
}

const typed = () => input?.value.trim() ?? "";

async function filter(): Promise<void> {
  if (!tree || !results || !empty || !emptyTitle || !status) return;
  const query = typed().toLowerCase();
  if (!query) return showTree();
  tree.hidden = true;
  const found = matches(await loadPages(), query);
  // The reader typed on while the list was loading: the later call shows its own results.
  if (query !== typed().toLowerCase()) return;
  results.replaceChildren(...found.slice(0, MOST_RESULTS).map(resultRow));
  results.hidden = found.length === 0;
  empty.hidden = found.length > 0;
  emptyTitle.textContent = (emptyTitle.dataset.text ?? "").replace("{query}", typed());
  const many = (status.dataset.many ?? "").replace("{count}", String(found.length));
  status.textContent = found.length === 1 ? (status.dataset.one ?? "") : many;
}

/** Filters now. A list that can't be read leaves nothing to show, which the tree covers. */
function filterNow(): void {
  filter().catch(showTree);
}

if (input) {
  input.addEventListener("input", filterNow);
  input.addEventListener("focus", () => void loadPages().catch(() => []), { once: true });

  find("filter-clear")?.addEventListener("click", () => {
    input.value = "";
    filterNow();
    input.focus();
  });

  document.addEventListener("keydown", (press) => {
    const isTyping = (press.target as Element).closest?.(
      "input, textarea, select, [contenteditable]",
    );
    if (press.key !== "/" || isTyping || press.metaKey || press.ctrlKey || press.altKey) return;
    press.preventDefault();
    if (hasDrawer()) setDrawer(true);
    input.focus();
  });
}
