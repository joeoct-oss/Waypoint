//
//  meta.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

export const meta = {
  language: "en",
  title: "Waypoint: typed, testable navigation for SwiftUI and UIKit",
  description:
    "Waypoint is an open source Swift package for typed, testable navigation in SwiftUI and UIKit. Screens report what happened, and coordinators decide where to go.",
  tagline: "Typed, testable navigation for SwiftUI and UIKit.",
  sloganFirst: "Connect every screen.",
  sloganSecond: "Know every route.",
  socialCard: "The Waypoint mark and the words: Connect every screen. Know every route.",
  /** A page's title in the browser's tab and in search results: the page, then the site. */
  pageTitle: (page: string) => `${page} · Waypoint`,
};
