//
//  links.test.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { expect, test } from "vitest";

import { anchorHref, pageHref, pagePath } from "@/docc/links";

test("A page's link ends with the slash the site serves it under", () => {
  expect(pageHref("/documentation/waypointcore/routes")).toBe(
    "/documentation/waypointcore/routes/",
  );
  expect(pageHref("/documentation/waypointcore/")).toBe("/documentation/waypointcore/");
});

test("A page's link keeps its anchor after the slash", () => {
  expect(pageHref("/documentation/waypointcore/routes#Overview")).toBe(
    "/documentation/waypointcore/routes/#Overview",
  );
});

test("A symbol's link keeps what an address allows and encodes the rest", () => {
  expect(pageHref("/documentation/waypointcore/stack/push(_:else:)")).toBe(
    "/documentation/waypointcore/stack/push(_:else:)/",
  );
  expect(pageHref("/documentation/waypointcore/stack/==(_:_:) <")).toBe(
    "/documentation/waypointcore/stack/==(_:_:)%20%3C/",
  );
});

test("A link leads back to the page's own address", () => {
  const path = "/documentation/waypointcore/stack/==(_:_:) <";

  expect(pagePath(pageHref(path))).toBe(path);
  expect(pagePath("/documentation/waypointcore/routes/#Overview")).toBe(
    "/documentation/waypointcore/routes",
  );
});

test("A link to an id on the same page encodes what an address can't hold", () => {
  expect(anchorHref("See-also")).toBe("#See-also");
  expect(anchorHref("a b")).toBe("#a%20b");
  expect(anchorHref("Guide-😀")).toBe("#Guide-%F0%9F%98%80");
});
