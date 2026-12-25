//
//  archive.test.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { expect, test } from "vitest";

import { filterList } from "@/docc/filter-list";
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
