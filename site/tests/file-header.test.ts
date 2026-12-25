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
  const source = "//\n//  route.swift\n//\n\n// Pushed and saved.\nstruct ProductRoute {}\n";

  expect(withoutFileHeader(source)).toBe("// Pushed and saved.\nstruct ProductRoute {}\n");
});

test("A comment that belongs to the code stays", () => {
  const source = "// Pushed and saved.\nstruct ProductRoute {}\n";

  expect(withoutFileHeader(source)).toBe(source);
});
