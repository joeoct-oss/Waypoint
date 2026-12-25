//
//  topics.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { signOf } from "../kinds";
import { pageHref } from "../links";
import type { Topic, TopicGroup, TopicSection, TopicSectionKind } from "../model";
import type { RawPage, RawTopicSection } from "../raw";
import type { PageContext } from "./context";
import { resolveInline } from "./inline";

/** Where the data keeps each of a page's lists of pages, in the order a page shows them. */
const sectionKeys: [TopicSectionKind, keyof RawPage, string][] = [
  ["topics", "topicSections", "topics"],
  ["defaultImplementations", "defaultImplementationsSections", "default-implementations"],
  ["relationships", "relationshipsSections", "relationships"],
  ["seeAlso", "seeAlsoSections", "see-also"],
];

function resolveTopic(identifier: string, context: PageContext): Topic {
  const target = context.reference(identifier);
  const address = target.url?.split("#", 1)[0];
  const kind = address ? (context.archive.entries.get(address)?.kind ?? "article") : undefined;
  const sign = signOf(kind);
  return {
    title: target.title,
    ...(target.url ? { href: pageHref(target.url) } : {}),
    letter: sign.letter,
    family: sign.family,
    isSymbol: sign.family !== "article",
    abstract: resolveInline(target.abstract ?? [], context),
    isRequired: target.required === true,
    isDeprecated: target.deprecated === true,
  };
}

/**
 * Returns one of the page's lists of pages, each group under its heading.
 *
 * @param taken The ids the page's headings have so far. A group can share its name with a
 *   heading of the text, which has the id already, so the group's id then starts with its
 *   list's own.
 */
function resolveGroups(
  sections: RawTopicSection[],
  anchor: string,
  taken: Set<string>,
  context: PageContext,
): TopicGroup[] {
  return sections.map((section) => {
    const topics = section.identifiers.map((each) => resolveTopic(each, context));
    if (!section.title) return { topics };
    const plain = section.anchor ?? section.title.replace(/\W+/g, "-");
    const own = taken.has(plain) ? `${anchor}-${plain}` : plain;
    taken.add(own);
    return { title: section.title, anchor: own, topics };
  });
}

/** Returns the page's lists of pages: topics, default implementations and the rest. */
export function resolveTopicSections(context: PageContext, taken: Set<string>): TopicSection[] {
  const found: TopicSection[] = [];
  for (const [kind, key, anchor] of sectionKeys) {
    const sections = (context.raw[key] ?? []) as RawTopicSection[];
    if (sections.length > 0) {
      taken.add(anchor);
      found.push({ kind, anchor, groups: resolveGroups(sections, anchor, taken, context) });
    }
  }
  return found;
}
