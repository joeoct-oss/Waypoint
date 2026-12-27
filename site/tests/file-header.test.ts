//
//  file-header.test.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { expect, test } from "vitest";

import { withoutFileHeader } from "@/code/file-header";

test("A page shows a source file's code without its header", () => {
  const source =
    "//\n//  route.swift\n//\n//  Created by Someone.\n//\n\n// Pushed and saved.\nstruct ProductRoute {}\n";

  expect(withoutFileHeader(source)).toBe("// Pushed and saved.\nstruct ProductRoute {}\n");
});

test("A comment that belongs to the code stays", () => {
  const attached = "// Pushed and saved.\nstruct ProductRoute {}\n";
  const apart = "// Pushed and saved.\n\nstruct ProductRoute {}\n";

  expect(withoutFileHeader(attached)).toBe(attached);
  expect(withoutFileHeader(apart)).toBe(apart);
});
