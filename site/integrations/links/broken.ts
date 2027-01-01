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
  /** Each page's anchors, by the page's address with nothing encoded, such as `/examples/`. */
  anchors: Map<string, Set<string>>;
  /** The address of every other built file, nothing encoded either, such as `/favicon.svg`. */
  files: Set<string>;
  /** The site's own origin. Links to anywhere else are not checked. */
  origin: string;
}

/** Returns a page's own URL, from its address with nothing encoded. */
function urlOf(page: string, origin: string): URL {
  return new URL(page.split("/").map(encodeURIComponent).join("/"), origin);
}

/** Returns the address a link leads to inside the site, or nothing when it leaves the site. */
function target(link: string, page: string, origin: string): URL | undefined {
  const url = new URL(link, urlOf(page, origin));
  return url.origin === origin && /^https?:$/.test(url.protocol) ? url : undefined;
}

/** Returns text of an address with its percent codes read; text that holds no valid code stays. */
function decoded(text: string): string {
  try {
    return decodeURIComponent(text);
  } catch {
    return text;
  }
}

/**
 * Says whether a page has the place a link's hash names, looked up the way a browser does. What
 * follows `:~:` is for the browser, such as a piece of text to mark, and names no place.
 */
function hasAnchor(anchors: Set<string>, hash: string): boolean {
  const [fragment = ""] = hash.slice(1).split(":~:", 1);
  if (fragment === "" || anchors.has(fragment) || anchors.has(decoded(fragment))) return true;
  return fragment.toLowerCase() === "top";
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
    const address = decoded(url.pathname);
    const anchors = site.anchors.get(address);
    if (!anchors && !site.files.has(address)) {
      broken.push({ page, link, reason: "no such page" });
    } else if (anchors && !hasAnchor(anchors, url.hash)) {
      broken.push({ page, link, reason: "no such anchor" });
    }
  }
  return broken;
}
