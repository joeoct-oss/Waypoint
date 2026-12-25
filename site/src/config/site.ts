//
//  site.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** The site's addresses and facts that aren't words. Every word a reader sees is in `l10n`. */
export const site = {
  name: "Waypoint",
  address: "https://waypoint.yousefmohamed.com",
  repository: "https://github.com/joeoct-oss/Waypoint",
  exampleApp: "https://github.com/joeoct-oss/Waypoint/tree/main/Example",
  /** The line that adds the package to an app, in the pieces a narrow screen may break it at. */
  packageLine: [
    ".package(url: ",
    '"https://github.com/',
    "joeoct-oss/",
    'Waypoint", ',
    'branch: "main")',
  ],
  author: "Yousef Mohamed",
  authorAddress: "https://github.com/JoeOCT91",
  licenceAddress: "https://github.com/joeoct-oss/Waypoint/blob/main/LICENSE",
  language: "Swift",
  systems: "iOS 17+, macOS 14+",
  socialCard: { path: "/images/social-card.png", width: 1280, height: 640 },
} as const;

/**
 * Where the appearance a reader chose is kept, the same key DocC's own pages use. It stands on
 * its own so the appearance script carries this one value and not the whole of `site`.
 */
export const appearanceKey = "developer.setting.preferredColorScheme";

/** The pages other pages link to by name. */
export const routes = {
  home: "/",
  documentation: "/documentation/",
  tutorials: "/tutorials/waypoint/",
  examples: "/examples/",
  sitemap: "/sitemap-index.xml",
  getStarted: "/documentation/waypointcore/routes/",
  guides: {
    routes: "/documentation/waypointcore/routes/",
    stack: "/documentation/waypointcore/stacknavigation/",
    flows: "/documentation/waypointcore/coordinatorsandchildflows/",
    links: "/documentation/waypointcore/deeplinks/",
    testing: "/documentation/waypointcore/testingyournavigation/",
    events: "/documentation/waypointcore/eventsandlogging/",
  },
} as const;

export type GuideId = keyof typeof routes.guides;
