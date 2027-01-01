//
//  inline.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { referenceHref } from "../links";
import type { Inline } from "../model";
import type { RawInline } from "../raw";
import type { PageContext } from "./context";

/**
 * Returns a mention of a page in a sentence: a symbol in the code font, a page by title.
 *
 * @param label The link's own words, which stand in place of either.
 */
function resolveMention(identifier: string, context: PageContext, label?: string): Inline {
  const target = context.reference(identifier);
  if (target.type === "unresolvable" || !target.url) {
    return { type: "mention", title: label ?? target.title, isCode: label === undefined };
  }
  // A module's name reads as a name, not as code.
  const isCode = label === undefined && target.kind === "symbol" && target.role === "symbol";
  const href = referenceHref(target.type, target.url);
  return { type: "mention", title: label ?? target.title, href, isCode };
}

/** Returns a run of text with its code, emphasis and links. */
export function resolveInline(items: RawInline[], context: PageContext): Inline[] {
  return items.map((item): Inline => {
    switch (item.type) {
      case "text":
        return { type: "text", text: item.text ?? "" };
      case "codeVoice":
        return { type: "code", code: item.code ?? "" };
      case "strong":
      case "emphasis":
        return { type: item.type, content: resolveInline(item.inlineContent ?? [], context) };
      case "reference":
        return resolveMention(item.identifier ?? "", context, item.overridingTitle);
      default:
        throw context.fail(`unknown text of kind ${item.type}`);
    }
  });
}

/** Returns the words of a run of text, with every space it holds. */
function wordsOf(items: Inline[]): string {
  const words = items.map((item) => {
    switch (item.type) {
      case "text":
        return item.text;
      case "code":
        return item.code;
      case "mention":
        return item.title;
      default:
        return wordsOf(item.content);
    }
  });
  return words.join("");
}

/** Returns a run of text without any markup, for a description. */
export function plainText(items: Inline[]): string {
  return wordsOf(items).trim();
}

export { resolveMention };
