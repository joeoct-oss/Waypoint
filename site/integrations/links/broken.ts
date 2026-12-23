//
//  broken.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import type { ScannedPage } from "./scan";

export interface BrokenLink {
  page: string;
  link: string;
  reason: "no such page" | "no such anchor";
}

/** Returns the address a link leads to inside the site, or nothing when it leaves the site. */
function target(link: string, page: string, origin: string): URL | undefined {
  const url = new URL(link, new URL(page, origin));
  return url.origin === origin && /^https?:$/.test(url.protocol) ? url : undefined;
}

/**
 * Returns every link that leads nowhere: to an address the site doesn't have, or to an anchor
 * its page doesn't have.
 *
 * - Parameters:
 *   - pages: Every built page by its address, such as `/examples/`.
 *   - files: The address of every other built file, such as `/favicon.svg`.
 *   - origin: The site's own origin. Links to anywhere else are not checked.
 */
export function brokenLinks(
  pages: Map<string, ScannedPage>,
  files: Set<string>,
  origin: string,
): BrokenLink[] {
  const broken: BrokenLink[] = [];
  for (const [page, { links }] of pages) {
    for (const link of links) {
      const url = target(link, page, origin);
      if (!url) continue;
      const found = pages.get(url.pathname);
      const anchor = decodeURIComponent(url.hash.slice(1));
      if (!found && !files.has(url.pathname)) broken.push({ page, link, reason: "no such page" });
      else if (found && anchor && !found.anchors.has(anchor))
        broken.push({ page, link, reason: "no such anchor" });
    }
  }
  return broken;
}
