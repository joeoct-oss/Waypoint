//
//  headings.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { L10n } from "@/l10n";

import type { Block, Heading, TopicSection } from "../model";
import type { RawBlock, RawPage } from "../raw";

const PAGE_HEADING = 2;

/** Returns every heading among some blocks, also those inside a note or a list. */
function headingsIn(blocks: Block[]): Extract<Block, { type: "heading" }>[] {
  return blocks.flatMap((block) => {
    switch (block.type) {
      case "heading":
        return [block];
      case "aside":
        return headingsIn(block.content);
      case "list":
        return block.items.flatMap(headingsIn);
      default:
        return [];
    }
  });
}

/** Returns the main headings one block brings: its own, or the one its parameters stand under. */
function mainHeadingsOf(block: Block): Heading[] {
  if (block.type === "parameters") {
    return [{ text: L10n.docs.parameters, anchor: block.anchor }];
  }
  return headingsIn([block])
    .filter((heading) => heading.level === PAGE_HEADING)
    .map(({ text, anchor }) => ({ text, anchor }));
}

function anchorsIn(blocks: RawBlock[]): string[] {
  return blocks.flatMap((block) => {
    const inside = [
      ...(block.content ?? []),
      ...(block.items ?? []).flatMap((each) => each.content),
    ];
    return [...(block.anchor === undefined ? [] : [block.anchor]), ...anchorsIn(inside)];
  });
}

/** Returns the ids DocC gave the headings of a page's text, which links from elsewhere name. */
export function headingAnchors(raw: RawPage): string[] {
  const sections = raw.primaryContentSections ?? [];
  const parameters = sections.flatMap((each) => each.parameters ?? []);
  return anchorsIn([
    ...(raw.deprecationSummary ?? []),
    ...[...sections, ...parameters].flatMap((each) => each.content ?? []),
  ]);
}

/** Returns the page's main headings, in the order the page shows them. */
export function mainHeadings(body: Block[], sections: TopicSection[]): Heading[] {
  const lists = sections.map(({ kind, anchor }) => ({ text: L10n.docs[kind], anchor }));
  return [...body.flatMap(mainHeadingsOf), ...lists];
}
