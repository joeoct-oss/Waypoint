//
//  inline.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { pageHref } from "../links";
import type { Inline } from "../model";
import type { RawInline } from "../raw";
import type { PageContext } from "./context";

/** Returns a mention of a page in a sentence: a symbol in the code font, a page by title. */
function resolveMention(identifier: string, context: PageContext): Inline {
  const target = context.reference(identifier);
  if (target.type === "unresolvable" || !target.url) {
    return { type: "mention", title: target.title, isCode: true };
  }
  // A module's name reads as a name, not as code.
  const isCode = target.kind === "symbol" && target.role === "symbol";
  const href = target.type === "link" ? target.url : pageHref(target.url);
  return { type: "mention", title: target.title, href, isCode };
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
        return resolveMention(item.identifier ?? "", context);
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
