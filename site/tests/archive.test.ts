//
//  archive.test.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { expect, test } from "vitest";

import { filterList } from "@/docc/filter-list";
import { resolveArticleSection } from "@/docc/resolve/article-section";
import { resolvePage } from "@/docc/resolve/page";

import { archiveOf, topic, type PageSketch } from "./support/archive";

const core = "/documentation/core";
const kit = "/documentation/kit";
const stackId = "s:4Core5StackV";

const module = (title: string): PageSketch => ({ metadata: { title, role: "collection" } });
const stack = (): PageSketch => ({
  metadata: { title: "Stack", role: "symbol", symbolKind: "struct", externalID: stackId },
});
const guide = (sketch: Partial<PageSketch> = {}): PageSketch => ({
  metadata: { title: "Routes", role: "article" },
  ...sketch,
});

/** A core module with a guide and a type, and a second module that shows the type again. */
function twoModules(routes = guide()) {
  return archiveOf(
    {
      [core]: module("Core"),
      [`${core}/routes`]: routes,
      [`${core}/stack`]: stack(),
      [kit]: module("Kit"),
      [`${kit}/stack`]: stack(),
    },
    [
      {
        type: "module",
        title: "Core",
        path: core,
        children: [
          { type: "groupMarker", title: "Essentials" },
          { type: "article", title: "Routes", path: `${core}/routes` },
          { type: "struct", title: "Stack", path: `${core}/stack` },
        ],
      },
      {
        type: "module",
        title: "Kit",
        path: kit,
        children: [{ type: "struct", title: "Stack", path: `${kit}/stack` }],
      },
    ],
  );
}

test("A page knows the pages it is inside, the documentation first", () => {
  const page = resolvePage(twoModules(), `${core}/routes`);

  expect(page.trail.map((crumb) => crumb.href)).toEqual([
    "/documentation/",
    "/documentation/core/",
    "/documentation/core/routes/",
  ]);
  expect(page.moduleTitle).toBe("Core");
});

test("A symbol shown again by another module names its own page as the canonical one", () => {
  const archive = twoModules();

  expect(resolvePage(archive, `${kit}/stack`).canonical).toBe("/documentation/core/stack/");
  expect(resolvePage(archive, `${core}/stack`).canonical).toBeUndefined();
});

test("The filter finds a symbol once, on its own page", () => {
  const found = filterList(twoModules()).filter((page) => page.title === "Stack");

  expect(found).toEqual([
    {
      title: "Stack",
      href: "/documentation/core/stack/",
      letter: "S",
      family: "type",
      inside: "Core",
    },
  ]);
});

test("The filter finds a page once when the index lists it under two headings", () => {
  const row = { type: "struct", title: "Stack", path: `${core}/stack` };
  const archive = archiveOf({ [core]: module("Core"), [`${core}/stack`]: stack() }, [
    { type: "module", title: "Core", path: core, children: [row, row] },
  ]);

  expect(filterList(archive).filter((page) => page.title === "Stack")).toHaveLength(1);
});

test("A page lists its headings in the order it shows them, each with an id of its own", () => {
  const heading = (text: string, anchor: string) => ({ type: "heading", level: 2, text, anchor });
  const reference = `doc://site${core}/stack`;
  const routes = guide({
    primaryContentSections: [
      { kind: "parameters", parameters: [{ name: "route", content: [] }] },
      {
        kind: "content",
        content: [heading("Parameters", "parameters"), heading("Topics", "topics")],
      },
    ],
    topicSections: [{ title: "Topics", anchor: "topics", identifiers: [reference] }],
    references: { [reference]: topic(`${core}/stack`, "Stack") },
  });

  const page = resolvePage(twoModules(routes), `${core}/routes`);
  const ids = [
    ...page.headings.map((each) => each.anchor),
    ...page.sections.flatMap((section) => section.groups.map((group) => group.anchor)),
  ];

  expect(page.headings.map((each) => each.text)).toEqual([
    "Parameters",
    "Parameters",
    "Topics",
    "Topics",
  ]);
  expect(new Set(ids).size).toBe(ids.length);
});

test("A description keeps the spaces inside its emphasis", () => {
  const routes = guide({
    abstract: [
      { type: "strong", inlineContent: [{ type: "codeVoice", code: "a " }] },
      { type: "text", text: "b" },
    ],
  });

  expect(resolvePage(twoModules(routes), `${core}/routes`).abstractText).toBe("a b");
});

test("A guide lists its main headings and links a mention to its page", () => {
  const stackReference = `doc://site${core}/stack`;
  const routes = guide({
    abstract: [{ type: "text", text: "Name each screen." }],
    primaryContentSections: [
      {
        kind: "content",
        content: [
          { type: "heading", level: 2, text: "Overview", anchor: "Overview" },
          { type: "paragraph", inlineContent: [{ type: "reference", identifier: stackReference }] },
          { type: "heading", level: 3, text: "Details", anchor: "Details" },
        ],
      },
    ],
    references: { [stackReference]: topic(`${core}/stack`, "Stack") },
  });

  const page = resolvePage(twoModules(routes), `${core}/routes`);

  expect(page.abstractText).toBe("Name each screen.");
  expect(page.headings).toEqual([{ text: "Overview", anchor: "Overview" }]);
  expect(page.body[1]).toEqual({
    type: "paragraph",
    content: [
      { type: "mention", title: "Stack", href: "/documentation/core/stack/", isCode: true },
    ],
  });
});

test("A link to a page the archive doesn't have stops the build and names the page", () => {
  const gone = `doc://site${core}/gone`;
  const routes = guide({
    abstract: [{ type: "reference", identifier: gone }],
    references: { [gone]: topic(`${core}/gone`, "Gone") },
  });

  expect(() => resolvePage(twoModules(routes), `${core}/routes`)).toThrow(
    "/documentation/core/routes: it links to /documentation/core/gone, which has no page",
  );
});

test("Content of a kind the site doesn't know stops the build", () => {
  const routes = guide({ abstract: [{ type: "video" }] });

  expect(() => resolvePage(twoModules(routes), `${core}/routes`)).toThrow(
    "unknown text of kind video",
  );
});

test("A table's cell that holds more than text stops the build", () => {
  const cell = [{ type: "codeListing", code: ["let it = 1"] }];
  const routes = guide({
    primaryContentSections: [{ kind: "content", content: [{ type: "table", rows: [[cell]] }] }],
  });

  expect(() => resolvePage(twoModules(routes), `${core}/routes`)).toThrow(
    "unknown content of kind codeListing in a table",
  );
});

test("A section of a kind the site doesn't know stops an example too", () => {
  const routes = guide({
    primaryContentSections: [
      {
        kind: "futureSection",
        content: [{ type: "heading", level: 3, text: "1. First", anchor: "1-First" }],
      },
    ],
  });

  expect(() => resolveArticleSection(twoModules(routes), `${core}/routes`, 1, "code")).toThrow(
    "unknown section of kind futureSection",
  );
});

test("A link keeps the words it was written with and the address it was given", () => {
  const address = "https://example.test/guide.html?q=swift";
  const link = (overridingTitle?: string) => ({
    type: "reference",
    identifier: address,
    ...(overridingTitle ? { overridingTitle } : {}),
  });
  const routes = guide({
    abstract: [link(), link("Second")],
    seeAlsoSections: [{ title: "Elsewhere", identifiers: [address] }],
    references: { [address]: { type: "link", title: "First", url: address } },
  });

  const page = resolvePage(twoModules(routes), `${core}/routes`);

  expect(page.abstract).toEqual([
    { type: "mention", title: "First", href: address, isCode: false },
    { type: "mention", title: "Second", href: address, isCode: false },
  ]);
  expect(page.sections[0]?.groups[0]?.topics[0]?.href).toBe(address);
});

test("A type in a declaration keeps the address it was given", () => {
  const address = "https://example.test/type.html?q=swift";
  const tokens = [{ kind: "typeIdentifier", text: "Route", identifier: address }];
  const routes = guide({
    primaryContentSections: [{ kind: "declarations", declarations: [{ tokens }] }],
    references: { [address]: { type: "link", title: "Route", url: address } },
  });

  const page = resolvePage(twoModules(routes), `${core}/routes`);

  expect(page.body).toMatchObject([
    { type: "declaration", declarations: [[{ text: "Route", colour: "type", href: address }]] },
  ]);
});

test("A panel of code, a heading and a list of pages never share an id", () => {
  const reference = `doc://site${core}/stack`;
  const listing = { type: "codeListing", syntax: "swift", code: ["let it = 1"] };
  const routes = guide({
    primaryContentSections: [
      {
        kind: "content",
        content: [
          listing,
          { type: "heading", level: 2, text: "Code 1", anchor: "code-1" },
          listing,
        ],
      },
    ],
    topicSections: [{ title: "Code 2", anchor: "code-2", identifiers: [reference] }],
    references: { [reference]: topic(`${core}/stack`, "Stack") },
  });

  const { body, sections } = resolvePage(twoModules(routes), `${core}/routes`);
  const ids = [
    ...body.map((block) => ("id" in block ? block.id : "anchor" in block && block.anchor)),
    ...sections.flatMap((section) => section.groups.map((group) => group.anchor)),
  ];

  expect(ids).toContain("code-1");
  expect(new Set(ids).size).toBe(4);
});

test("A page DocC's index leaves out takes its place inside the page that lists it", () => {
  const reference = `doc://site${core}/stack/push`;
  const archive = archiveOf(
    {
      [core]: module("Core"),
      [`${core}/stack`]: {
        ...stack(),
        topicSections: [{ title: "Pushing", identifiers: [reference] }],
      },
      [`${core}/stack/push`]: {
        identifier: { url: reference },
        metadata: { title: "push()", role: "symbol", symbolKind: "method" },
        hierarchy: { paths: [["doc://site/documentation/core", `doc://site${core}/stack`]] },
        references: { [`doc://site${core}/stack`]: topic(`${core}/stack`, "Stack") },
      },
    },
    [
      {
        type: "module",
        title: "Core",
        path: core,
        children: [{ type: "struct", title: "Stack", path: `${core}/stack` }],
      },
    ],
  );

  const page = resolvePage(archive, `${core}/stack/push`);

  expect(page.trail.map((crumb) => crumb.title)).toEqual([
    "Documentation",
    "Core",
    "Stack",
    "push()",
  ]);
});
