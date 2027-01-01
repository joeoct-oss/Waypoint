//
//  examples.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

export const examples = {
  eyebrow: "Examples",
  title: "Five flows from the example app",
  lead: "Login, tabs, a detail push, a sheet and a deep link, in one small shop app. They build on each other, and each page shows the whole code.",
  description:
    "Five draft navigation flows for Waypoint in SwiftUI and UIKit: login then tabs, one stack per tab, a detail push, a sheet that returns a result, and a deep link.",
  filtersLabel: "Show flows about",
  all: "All",
  /** The count beside the filters, which a screen reader hears when it changes. */
  countOne: "1 flow",
  count: "{count} flows",
  empty: "No flow is about this yet.",
  showAll: "Show all flows",
  draftLabel: "Draft",
  draft:
    "Part of the API these flows use is planned, not built yet, and can still change. The guides say what is built.",
  noteLabel: "Note",
  note: "The app is called Orbit Shop and lives in the package repository. Every flow has a SwiftUI and a UIKit version that share the same coordinators.",
  flow: (number: number) => `Flow ${number}`,
  flowOf: (number: number, count: number) => `Flow ${number} of ${count}`,
  drawing: (title: string) => `Diagram of the flow: ${title}`,
  versions: "Versions of this flow",
  swiftui: "SwiftUI",
  uikit: "UIKit",
  allExamples: "All examples",
  allExamplesNote: "Five flows",
  next: (number: number) => `Next · Flow ${number}`,
  about: "In this example",
  runsIn: "Runs in",
  runsInValue: "SwiftUI and UIKit",
  buildsOn: "Builds on",
  buildsOnNothing: "Nothing. Start here.",
  source: "Source",
  sourceSwiftui: "The SwiftUI article",
  sourceUikit: "The UIKit article",
  openRepository: "Open the example app",

  filters: { stacks: "Stacks", tabs: "Tabs", sheets: "Sheets", links: "Links", roots: "Roots" },
  tags: {
    roots: "Roots",
    coordinators: "Coordinators",
    tabs: "Tabs",
    stacks: "Stacks",
    routes: "Routes",
    sheets: "Sheets",
    results: "Results",
    links: "Links",
  },

  /** Each flow's card. The page's own words and code come from the example articles. */
  flows: {
    "login-then-tabs": {
      title: "Login, then the main tabs",
      text: "The app starts at login. When the user logs in, the coordinator switches the whole screen and releases the login flow.",
    },
    "tabs-one-stack-each": {
      title: "Tabs, one stack each",
      text: "A tab coordinator owns one stack for each tab. Each is made once and kept, so a tab keeps its place.",
    },
    "detail-push": {
      title: "A detail push",
      text: "One route type for each screen and one registration line each. The product opens from the list.",
    },
    "sheet-result": {
      title: "A sheet that returns a result",
      text: "The filter flow ends with a value. Swiping it away gives cancelled. The result arrives exactly once.",
    },
    "deep-link": {
      title: "A deep link",
      text: "A URL opens the product, with the screens under it in place. One step, however many screens.",
    },
  },
};
