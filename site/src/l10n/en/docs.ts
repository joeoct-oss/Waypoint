//
//  docs.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

export const docs = {
  title: "Documentation",
  browse: "Browse",
  closeNavigator: "Close the navigator",
  navigator: "Documentation",
  filter: "Filter",
  filterLabel: "Filter the pages by name",
  filterClear: "Clear the filter",
  /** The filter tells a screen reader how many pages it found. */
  filterFoundOne: "1 page",
  filterFound: "{count} pages",
  filterNone: "No page matches “{query}”",
  filterNoneHint: "The filter looks at page and symbol names in both modules.",
  breadcrumb: "Breadcrumb",
  onThisPage: "On this page",
  topics: "Topics",
  relationships: "Relationships",
  seeAlso: "See also",
  parameters: "Parameters",
  defaultImplementations: "Default implementations",
  mentionedIn: "Mentioned in",
  required: "Required",
  deprecated: "Deprecated",
  table: "Table",
  /** A page with no summary of its own gets this description for search engines. */
  fallbackDescription: (title: string, module: string) =>
    `${title}, in the documentation of ${module}.`,

  index: {
    eyebrow: "Documentation",
    title: "Two modules, one navigation model",
    lead: "The core holds navigation as plain values. The renderers draw it. Pick a module, or start with a guide.",
    description:
      "The documentation of Waypoint, typed and testable navigation for SwiftUI and UIKit: two modules, their guides and every public symbol.",
    guides: "Start with a guide",
    /** Under a module's card: how many guides it has. */
    articles: (count: number) => `${count} articles`,
    newHere: "New to Waypoint?",
    tutorial: "See the tutorials",
    or: "or",
    examples: "read the five example flows",
    end: ".",
  },

  modules: {
    waypointcore: {
      text: "The UI-agnostic navigation state engine: stacks, presentations and tabs as plain, observable values.",
      note: "builds on Linux",
    },
    waypoint: {
      text: "Draw that state with SwiftUI or UIKit, and mix them in one app.",
      note: "iOS 17+",
    },
  },

  /** The short line under each guide on the documentation's first page. */
  guides: {
    routes: "Name each screen with a small value type",
    stack: "Push, pop and replace, and know the outcome",
    flows: "Group screens and get a result back",
    links: "Turn a URL into navigation in one step",
    testing: "Real routers, no UI, any platform",
    events: "See what changed and where it came from",
  },
};
