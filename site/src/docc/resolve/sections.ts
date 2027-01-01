//
//  sections.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import type { CodeColour, CodeToken } from "@/code/swift";

import { referenceHref } from "../links";
import type { Block } from "../model";
import type { RawSection, RawToken } from "../raw";
import { resolveBlocks } from "./blocks";
import type { PageContext } from "./context";
import { resolveMention } from "./inline";

/** The kinds of piece in a declaration that take a colour. */
const tokenColours: Record<string, CodeColour> = {
  keyword: "keyword",
  attribute: "keyword",
  typeIdentifier: "type",
  number: "number",
  string: "string",
};

/** Returns one piece of a declaration, coloured, and linked when it names a type here. */
function resolveToken(token: RawToken, context: PageContext): CodeToken {
  const target = token.identifier ? context.reference(token.identifier) : undefined;
  if (target?.url) {
    return { text: token.text, colour: "type", href: referenceHref(target.type, target.url) };
  }
  const colour = tokenColours[token.kind];
  return colour ? { text: token.text, colour } : { text: token.text };
}

/** Returns one of the page's own sections: declaration, parameters, mentions or text. */
function resolveSection(section: RawSection, context: PageContext): Block[] {
  switch (section.kind) {
    case "declarations": {
      const declarations = (section.declarations ?? []).map((each) =>
        each.tokens.map((token) => resolveToken(token, context)),
      );
      return [{ type: "declaration", id: context.nextCodeId(), declarations }];
    }
    case "parameters": {
      const items = (section.parameters ?? []).map((each) => ({
        name: each.name,
        content: resolveBlocks(each.content, context),
      }));
      return [{ type: "parameters", anchor: context.anchors.take("parameters"), items }];
    }
    case "mentions": {
      const pages = (section.mentions ?? []).map((each) => resolveMention(each, context));
      return [{ type: "mentions", pages }];
    }
    case "content":
      return resolveBlocks(section.content ?? [], context);
    default:
      throw context.fail(`unknown section of kind ${section.kind}`);
  }
}

/** Returns the page's own content, section after section. */
export function resolveBody(context: PageContext): Block[] {
  const sections = context.raw.primaryContentSections ?? [];
  return sections.flatMap((section) => resolveSection(section, context));
}
