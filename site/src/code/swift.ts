//
//  swift.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/**
 * Colours Swift code for the pages. It reads code the way a reader does, not the way a
 * compiler does: a comment, a string, a number, a keyword, or a name that starts with a
 * capital letter, which Swift's own naming makes a type.
 */

export type CodeColour = "keyword" | "type" | "number" | "string" | "comment";

/** A piece of code: its text, its colour when it has one, and where it leads when it links. */
export interface CodeToken {
  text: string;
  colour?: CodeColour;
  href?: string;
}

const keywords = new Set([
  ...["actor", "any", "as", "async", "await", "break", "case", "catch", "class", "continue"],
  ...["default", "defer", "do", "else", "enum", "extension", "false", "final", "for", "func"],
  ...["guard", "if", "import", "in", "init", "inout", "is", "let", "nil", "nonisolated"],
  ...["private", "protocol", "public", "repeat", "return", "self", "Self", "some", "static"],
  ...["struct", "super", "switch", "throw", "throws", "true", "try", "typealias", "var"],
  ...["where", "while"],
]);

const pieces = new RegExp(
  [
    /(?<comment>\/\/[^\n]*|\/\*[^]*?\*\/)/,
    /(?<string>"""[^]*?"""|"(?:[^"\\\n]|\\.)*")/,
    /(?<keyword>[@#][A-Za-z_]\w*)/,
    /(?<number>\b\d[\d_]*(?:\.\d+)?\b)/,
    /(?<word>[A-Za-z_]\w*)/,
  ]
    .map((piece) => piece.source)
    .join("|"),
  "g",
);

/** Returns a name's colour: a keyword's, a type's, or none. */
function wordColour(word: string): CodeColour | undefined {
  if (keywords.has(word)) return "keyword";
  return /^[A-Z]/.test(word) ? "type" : undefined;
}

/** Returns Swift code as pieces, each with the colour of its kind. */
export function colourSwift(code: string): CodeToken[] {
  const tokens: CodeToken[] = [];
  let position = 0;
  for (const match of code.matchAll(pieces)) {
    if (match.index > position) tokens.push({ text: code.slice(position, match.index) });
    const [kind] = Object.entries(match.groups ?? {}).find(([, text]) => text !== undefined) ?? [];
    const colour = kind === "word" ? wordColour(match[0]) : (kind as CodeColour);
    tokens.push(colour ? { text: match[0], colour } : { text: match[0] });
    position = match.index + match[0].length;
  }
  if (position < code.length) tokens.push({ text: code.slice(position) });
  return tokens;
}

/** Returns code in the given language as pieces: Swift coloured, anything else plain. */
export function colourCode(code: string, language: "swift" | "text"): CodeToken[] {
  return language === "swift" ? colourSwift(code) : [{ text: code }];
}
