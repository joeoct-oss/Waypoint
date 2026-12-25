//
//  broken.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

export interface BrokenLink {
  page: string;
  link: string;
  reason: "no such page" | "no such anchor";
}

/** What the site has for a link to lead to. */
export interface SiteMap {
  /** Each page's anchors, by the page's address, such as `/examples/`. */
  anchors: Map<string, Set<string>>;
  /** The address of every other built file, such as `/favicon.svg`. */
  files: Set<string>;
  /** The site's own origin. Links to anywhere else are not checked. */
  origin: string;
}

/** Returns the address a link leads to inside the site, or nothing when it leaves the site. */
function target(link: string, page: string, origin: string): URL | undefined {
  const url = new URL(link, new URL(page, origin));
  return url.origin === origin && /^https?:$/.test(url.protocol) ? url : undefined;
}

/**
 * Returns the links of one page that lead nowhere: to an address the site doesn't have, or to
 * an anchor its page doesn't have.
 */
export function brokenLinks(page: string, links: Iterable<string>, site: SiteMap): BrokenLink[] {
  const broken: BrokenLink[] = [];
  for (const link of links) {
    const url = target(link, page, site.origin);
    if (!url) continue;
    const anchors = site.anchors.get(url.pathname);
    const anchor = decodeURIComponent(url.hash.slice(1));
    if (!anchors && !site.files.has(url.pathname)) {
      broken.push({ page, link, reason: "no such page" });
    } else if (anchors && anchor && !anchors.has(anchor)) {
      broken.push({ page, link, reason: "no such anchor" });
    }
  }
  return broken;
}
