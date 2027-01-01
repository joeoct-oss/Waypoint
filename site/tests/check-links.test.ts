//
//  check-links.test.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { expect, test } from "vitest";

import { brokenLinks } from "../integrations/links/broken";
import { scanPage } from "../integrations/links/scan";
import { linkErrors } from "./support/built-site";

const origin = "https://example.test";

/** Returns what the link check says about a site of the given pages. */
function check(pages: Record<string, string>, files: string[] = []) {
  const scanned = Object.entries(pages).map(([path, html]) => [path, scanPage(html)] as const);
  const anchors = new Map(scanned.map(([path, page]) => [path, page.anchors]));
  const site = { anchors, files: new Set(files), origin };
  return scanned.flatMap(([path, page]) => brokenLinks(path, page.links, site));
}

test("A link to a page and an anchor the site has is fine", () => {
  const broken = check(
    {
      "/": '<a class="x" href="/guide/#start">Guide</a><a href="#top">Top</a><p id="top"></p>',
      "/guide/": '<h2 id="start">Start</h2><a href="../">Back</a><a href="/favicon.svg">Icon</a>',
    },
    ["/favicon.svg"],
  );

  expect(broken).toEqual([]);
});

test("A link to an address the site doesn't have is reported with its page", () => {
  const broken = check({ "/": '<a href="/gone/">Gone</a>' });

  expect(broken).toEqual([{ page: "/", link: "/gone/", reason: "no such page" }]);
});

test("A link to an anchor its page doesn't have is reported", () => {
  const broken = check({ "/": '<a href="/guide/#end">End</a>', "/guide/": '<h2 id="start"></h2>' });

  expect(broken).toEqual([{ page: "/", link: "/guide/#end", reason: "no such anchor" }]);
});

test("An encoded anchor finds the id it names", () => {
  const broken = check({ "/": '<a href="#a%20b&amp;c">There</a><p id="a b&amp;c"></p>' });

  expect(broken).toEqual([]);
});

test("An anchor written with codes finds the id that holds the same codes", () => {
  const broken = check({
    "/": '<a href="#%25">Share</a><p id="%25"></p><a href="#a%26quot%3Bb">Code</a><p id="a&amp;quot;b"></p>',
  });

  expect(broken).toEqual([]);
});

test("A link to the top of a page needs no anchor", () => {
  const broken = check({ "/": '<a href="#top">Top</a>' });

  expect(broken).toEqual([]);
});

test("An encoded address finds the file it names", () => {
  const broken = check({ "/": '<a href="/a%20guide.pdf">Guide</a>' }, ["/a guide.pdf"]);

  expect(broken).toEqual([]);
});

test("A link beside a page whose address holds a question mark finds its page", () => {
  const broken = check({ "/guide?one/": '<a href="child/">Child</a>', "/guide?one/child/": "" });

  expect(broken).toEqual([]);
});

test("A link is read from its own attribute, not from one that ends the same", () => {
  const broken = check({ "/": '<a data-href="/" href="/gone/">Gone</a>' });

  expect(broken).toEqual([{ page: "/", link: "/gone/", reason: "no such page" }]);
});

test("A link that leaves the site is not checked", () => {
  const broken = check({
    "/": '<a href="https://elsewhere.test/x">Out</a><a href="mailto:a@b.test">Mail</a>',
  });

  expect(broken).toEqual([]);
});

test("An address inside a comment or a script is neither a link nor an anchor", () => {
  const broken = check({
    "/": '<a href="#gone">Go</a><!-- <p id="gone"></p><a href="/old/">Old</a> --><script>`<p id="gone"><a href="/new/">`</script>',
  });

  expect(broken).toEqual([{ page: "/", link: "#gone", reason: "no such anchor" }]);
});

test("A link after an element whose name only starts like a script is checked", () => {
  const broken = check({
    "/": '<script-note></script-note><a href="/missing/">Go</a><script>0</script>',
  });

  expect(broken).toEqual([{ page: "/", link: "/missing/", reason: "no such page" }]);
});

test("A link to a piece of text needs only the place it names beside it", () => {
  const broken = check({
    "/": '<a href="#:~:text=Start">Text</a><a href="#start:~:text=Start">Both</a><a href="#end:~:text=Start">Neither</a><h2 id="start"></h2>',
  });

  expect(broken).toEqual([{ page: "/", link: "#end:~:text=Start", reason: "no such anchor" }]);
});

test("A folder's index is found by the folder's address and by its own", async () => {
  const errors = await linkErrors({
    "index.html":
      '<a href="/guide/#start">Guide</a><a href="/guide/index.html#start">File</a><a href="/guide/index.html#end">End</a>',
    "guide/index.html": '<h2 id="start"></h2>',
  });

  expect(errors).toEqual(["/: /guide/index.html#end (no such anchor)"]);
});

test("A page whose name only ends like an index is found by its whole name", async () => {
  const errors = await linkErrors({
    "index.html": '<a href="/myindex.html#start">Mine</a><a href="/my#start">Cut</a>',
    "myindex.html": '<h2 id="start"></h2>',
  });

  expect(errors).toEqual(["/: /my#start (no such page)"]);
});

test("A percent sign in a file's name is part of the name", async () => {
  const errors = await linkErrors({
    "index.html": '<a href="/a%2520b.pdf">Right</a><a href="/a%20b.pdf">Wrong</a>',
    "a%20b.pdf": "",
  });

  expect(errors).toEqual(["/: /a%20b.pdf (no such page)"]);
});
