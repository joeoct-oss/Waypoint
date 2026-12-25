//
//  answers.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** What answer engines read at /llms.txt: a plain summary of the site with its links. */
export const answers = {
  summary:
    "Waypoint is an open source Swift package for typed, testable navigation in SwiftUI and UIKit apps. A screen is named by a small route value, a router owns each stack, and coordinators group screens into flows and decide where to go, so navigation can be read, logged and tested without a user interface.",
  factsTitle: "Facts",
  facts: [
    "Language: Swift 6. Platforms: iOS 17+ and macOS 14+. The core module also builds and tests on Linux.",
    "Two modules: WaypointCore holds navigation state as plain, observable values; Waypoint draws it with SwiftUI or UIKit renderers.",
    "Install with Swift Package Manager from https://github.com/joeoct-oss/Waypoint.",
    "Licence: MIT. Author: Yousef Mohamed.",
  ],
  guidesTitle: "Guides",
  examplesTitle: "Examples",
  modulesTitle: "API reference",
  moduleLine: (module: string) => `Every public symbol of the ${module} module.`,
  moreTitle: "More",
  sitemap: "Every page of the site",
  repository: "Source code and issues",
};
