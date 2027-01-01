//
//  blocks.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import type { AsideStyle, Block, Inline } from "../model";
import type { RawBlock } from "../raw";
import type { PageContext } from "./context";
import { resolveInline } from "./inline";

const asideStyles: readonly string[] = ["note", "tip", "important", "warning"];

const titleCase = (word: string) => word.charAt(0).toUpperCase() + word.slice(1);

function resolveAside(block: RawBlock, context: PageContext): Block {
  const style = block.style ?? "";
  if (!asideStyles.includes(style)) {
    throw context.fail(`unknown aside of style ${style}`);
  }
  return {
    type: "aside",
    style: style as AsideStyle,
    label: block.name ?? titleCase(style),
    content: resolveBlocks(block.content ?? [], context),
  };
}

/** Returns the text of one block of a table's cell, which can hold nothing but paragraphs. */
function resolveCellText(block: RawBlock, context: PageContext): Inline[] {
  if (block.type !== "paragraph") {
    throw context.fail(`unknown content of kind ${block.type} in a table`);
  }
  return resolveInline(block.inlineContent ?? [], context);
}

/** Returns a table whose first row names its columns. */
function resolveTable(block: RawBlock, context: PageContext): Block {
  const space: Inline = { type: "text", text: " " };
  const cell = (blocks: RawBlock[]) =>
    blocks.flatMap((each, place) => [
      ...(place > 0 ? [space] : []),
      ...resolveCellText(each, context),
    ]);
  const [head = [], ...rows] = (block.rows ?? []).map((row) => row.map(cell));
  return { type: "table", head, rows };
}

function resolveBlock(block: RawBlock, context: PageContext): Block {
  switch (block.type) {
    case "paragraph":
      return { type: "paragraph", content: resolveInline(block.inlineContent ?? [], context) };
    case "heading":
      return {
        type: "heading",
        level: block.level ?? 2,
        text: block.text ?? "",
        anchor: block.anchor ?? "",
      };
    case "codeListing":
      return {
        type: "code",
        id: context.nextCodeId(),
        language: block.syntax === "swift" ? "swift" : "text",
        code: (block.code ?? []).join("\n"),
      };
    case "unorderedList":
    case "orderedList":
      return {
        type: "list",
        isOrdered: block.type === "orderedList",
        items: (block.items ?? []).map((item) => resolveBlocks(item.content, context)),
      };
    case "aside":
      return resolveAside(block, context);
    case "table":
      return resolveTable(block, context);
    default:
      throw context.fail(`unknown content of kind ${block.type}`);
  }
}

/** Returns paragraphs, code, lists and the rest, in order. */
export function resolveBlocks(blocks: RawBlock[], context: PageContext): Block[] {
  return blocks.map((block) => resolveBlock(block, context));
}
