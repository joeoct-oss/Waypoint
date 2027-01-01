//
//  raw.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/**
 * The shapes of the data DocC writes for each page, as far as the site reads them. DocC reads
 * the sources and the articles, resolves their links, and writes what each page says as JSON,
 * with an index of how the pages nest.
 */

export interface RawInline {
  type: string;
  text?: string;
  code?: string;
  identifier?: string;
  /** The words a link was written with, when they aren't its page's title. */
  overridingTitle?: string;
  inlineContent?: RawInline[];
}

export interface RawBlock {
  type: string;
  inlineContent?: RawInline[];
  level?: number;
  text?: string;
  anchor?: string;
  code?: string[];
  syntax?: string;
  items?: { content: RawBlock[] }[];
  style?: string;
  name?: string;
  content?: RawBlock[];
  rows?: RawBlock[][][];
}

export interface RawToken {
  kind: string;
  text: string;
  identifier?: string;
}

export interface RawSection {
  kind: string;
  declarations?: { tokens: RawToken[] }[];
  parameters?: { name: string; content: RawBlock[] }[];
  mentions?: string[];
  content?: RawBlock[];
}

export interface RawTopicSection {
  title?: string;
  anchor?: string;
  identifiers: string[];
}

export interface RawReference {
  type: string;
  title: string;
  url?: string;
  kind?: string;
  role?: string;
  abstract?: RawInline[];
  required?: boolean;
  deprecated?: boolean;
}

export interface RawPage {
  identifier: { url: string };
  metadata: {
    title: string;
    role?: string;
    roleHeading?: string;
    symbolKind?: string;
    externalID?: string;
    platforms?: { name: string; introducedAt: string }[];
  };
  hierarchy?: { paths: string[][] };
  abstract?: RawInline[];
  deprecationSummary?: RawBlock[];
  primaryContentSections?: RawSection[];
  topicSections?: RawTopicSection[];
  defaultImplementationsSections?: RawTopicSection[];
  relationshipsSections?: RawTopicSection[];
  seeAlsoSections?: RawTopicSection[];
  references: Record<string, RawReference>;
}

/** One node of DocC's index: a page's row, or the heading over the rows after it. */
export interface RawIndexNode {
  type: string;
  title: string;
  path?: string;
  children?: RawIndexNode[];
}

export interface RawIndex {
  interfaceLanguages: { swift: RawIndexNode[] };
}
