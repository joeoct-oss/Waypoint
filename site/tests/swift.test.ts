//
//  swift.test.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { expect, test } from "vitest";

import { colourCode, colourSwift } from "@/code/swift";

const colourOf = (code: string, text: string) =>
  colourSwift(code).find((token) => token.text === text)?.colour;

test("Colouring changes no character of the code", () => {
  const code =
    'struct ProductRoute: Route {\n  let id: Int // the product\n  let name = "tea"\n}\n';

  const text = colourSwift(code)
    .map((token) => token.text)
    .join("");

  expect(text).toBe(code);
});

test("A keyword, a type, a number and an attribute each get their own colour", () => {
  const code = "@MainActor func push(_ route: ProductRoute, count: Int = 42)";

  expect(colourOf(code, "func")).toBe("keyword");
  expect(colourOf(code, "@MainActor")).toBe("keyword");
  expect(colourOf(code, "ProductRoute")).toBe("type");
  expect(colourOf(code, "42")).toBe("number");
  expect(colourOf(code, "route")).toBeUndefined();
});

test("A keyword inside a comment or a string keeps the colour of what it is in", () => {
  const tokens = colourSwift('// let it be\nlet text = "return Self"');

  expect(tokens[0]).toEqual({ text: "// let it be", colour: "comment" });
  expect(tokens.at(-1)).toEqual({ text: '"return Self"', colour: "string" });
});

test("A block comment ends where the outer one does", () => {
  const tokens = colourSwift("/* outer /* inner */ return Self */ let");

  expect(tokens).toEqual([
    { text: "/* outer /* inner */ return Self */", colour: "comment" },
    { text: " " },
    { text: "let", colour: "keyword" },
  ]);
});

test.each(['#"say "return Self" now"#', '##"a "# b"##', '#"""\nlet "x"\n"""#'])(
  "A raw string ends at the mark it started with: %s",
  (text) => {
    expect(colourSwift(`${text} let`)[0]).toEqual({ text, colour: "string" });
  },
);

test("Code in another language stays plain", () => {
  expect(colourCode("let it be", "text")).toEqual([{ text: "let it be" }]);
});
