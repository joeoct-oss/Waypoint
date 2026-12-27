//
//  article-section.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import type { Archive } from "../archive";
import type { Block } from "../model";
import type { RawBlock, RawSection } from "../raw";
import { resolveBlocks } from "./blocks";
import { PageContext } from "./context";

const SECTION_LEVEL = 3;

/** Returns whether a block is the heading that opens the section of a number, as in "2. Tabs". */
function opensSection(block: RawBlock, number: number): boolean {
  return block.level === SECTION_LEVEL && new RegExp(`^${number}\\.\\s`).test(block.text ?? "");
}

/** Returns the text of one of an article's own sections, the only kind an article has. */
function contentOf(section: RawSection, context: PageContext): RawBlock[] {
  if (section.kind !== "content") {
    throw context.fail(`unknown section of kind ${section.kind} in an article`);
  }
  return section.content ?? [];
}

/**
 * Returns the content of an article's section whose heading starts with a number, read as the
 * article's own page reads it, links and all. The section ends at the next heading of its
 * level or above.
 *
 * @param codePrefix Starts the ids of the section's panels of code.
 */
export function resolveArticleSection(
  archive: Archive,
  path: string,
  number: number,
  codePrefix: string,
): Block[] {
  const context = new PageContext(archive, path, codePrefix);
  const blocks = (context.raw.primaryContentSections ?? []).flatMap((each) =>
    contentOf(each, context),
  );
  const start = blocks.findIndex(
    (block) => block.type === "heading" && opensSection(block, number),
  );
  if (start < 0) {
    throw context.fail(`no section starts with “${number}.”, which an example stands for`);
  }
  const rest = blocks.slice(start + 1);
  const end = rest.findIndex(
    (block) => block.type === "heading" && (block.level ?? 0) <= SECTION_LEVEL,
  );
  return resolveBlocks(end < 0 ? rest : rest.slice(0, end), context);
}
