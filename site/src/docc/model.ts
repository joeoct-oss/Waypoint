//
//  model.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/**
 * A documentation page as the site shows it: DocC's data with every link resolved and every
 * kind of content named, so a component only draws what it is given.
 */

import type { CodeToken } from "@/code/swift";

import type { Family } from "./kinds";

export type Inline =
  | { type: "text"; text: string }
  | { type: "code"; code: string }
  | { type: "strong" | "emphasis"; content: Inline[] }
  | { type: "mention"; title: string; href?: string; isCode: boolean };

export type AsideStyle = "note" | "tip" | "important" | "warning";

export type Block =
  | { type: "paragraph"; content: Inline[] }
  | { type: "heading"; level: number; text: string; anchor: string }
  | { type: "code"; id: string; language: "swift" | "text"; code: string }
  | { type: "declaration"; id: string; declarations: CodeToken[][] }
  | { type: "list"; isOrdered: boolean; items: Block[][] }
  | { type: "aside"; style: AsideStyle; label: string; content: Block[] }
  | { type: "table"; head: Inline[][]; rows: Inline[][][] }
  | { type: "parameters"; anchor: string; items: { name: string; content: Block[] }[] }
  | { type: "mentions"; pages: Inline[] };

/** One row of a list of pages: the page's sign, its name and what it is about. */
export interface Topic {
  title: string;
  href?: string;
  letter: string;
  family: Family;
  isSymbol: boolean;
  abstract: Inline[];
  isRequired: boolean;
  isDeprecated: boolean;
}

export interface TopicGroup {
  title?: string;
  anchor?: string;
  topics: Topic[];
}

export type TopicSectionKind = "topics" | "defaultImplementations" | "relationships" | "seeAlso";

export interface TopicSection {
  kind: TopicSectionKind;
  anchor: string;
  groups: TopicGroup[];
}

export interface Heading {
  text: string;
  anchor: string;
}

export interface Crumb {
  title: string;
  href: string;
}

export interface DocPage {
  /** DocC's address of the page, without the slash at its end. */
  path: string;
  href: string;
  title: string;
  /** DocC's words for what the page is, such as "Structure" or "Article". */
  roleHeading: string;
  family: Family;
  isSymbol: boolean;
  isArticle: boolean;
  isModule: boolean;
  moduleTitle: string;
  abstract: Inline[];
  abstractText: string;
  /** The small facts under a symbol's title: its module and the systems it runs on. */
  facts: string[];
  deprecation?: Block[];
  body: Block[];
  sections: TopicSection[];
  /** The page's main headings, for the list of what is on it. */
  headings: Heading[];
  /** The pages this one is inside, the module first, then the page itself. */
  trail: Crumb[];
  /** The page that says the same, when this one only shows another module's symbol again. */
  canonical?: string;
}
