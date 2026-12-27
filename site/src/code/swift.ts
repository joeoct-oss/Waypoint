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
    /(?<comment>\/\/[^\n]*|\/\*)/,
    // A raw string ends at a quote with as many # after it as it starts with.
    /(?<string>(?<hashes>#+)(?:"""[^]*?"""|"[^\n]*?")\k<hashes>|"""[^]*?"""|"(?:[^"\\\n]|\\.)*")/,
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

/** Returns where the block comment that starts at a place ends. Swift's can hold others. */
function commentEnd(code: string, start: number): number {
  let depth = 0;
  for (const mark of code.slice(start).matchAll(/\/\*|\*\//g)) {
    depth += mark[0] === "/*" ? 1 : -1;
    if (depth === 0) return start + mark.index + mark[0].length;
  }
  return code.length;
}

/** Returns Swift code as pieces, each with the colour of its kind. */
export function colourSwift(code: string): CodeToken[] {
  const tokens: CodeToken[] = [];
  const reader = new RegExp(pieces);
  let position = 0;
  for (let match = reader.exec(code); match; match = reader.exec(code)) {
    if (match[0] === "/*") reader.lastIndex = commentEnd(code, match.index);
    const text = code.slice(match.index, reader.lastIndex);
    if (match.index > position) tokens.push({ text: code.slice(position, match.index) });
    const [kind] =
      Object.entries(match.groups ?? {}).find(([, found]) => found !== undefined) ?? [];
    const colour = kind === "word" ? wordColour(text) : (kind as CodeColour);
    tokens.push(colour ? { text, colour } : { text });
    position = reader.lastIndex;
  }
  if (position < code.length) tokens.push({ text: code.slice(position) });
  return tokens;
}

/** Returns code in the given language as pieces: Swift coloured, anything else plain. */
export function colourCode(code: string, language: "swift" | "text"): CodeToken[] {
  return language === "swift" ? colourSwift(code) : [{ text: code }];
}
