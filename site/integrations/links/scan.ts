//
//  scan.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** What one built page offers to links (its anchors) and asks of them (its own links). */
export interface ScannedPage {
  anchors: Set<string>;
  links: string[];
}

const ANCHOR = /\sid="([^"]+)"/g;
const LINK = /<a\s[^>]*?href="([^"]*)"/g;

const decode = (text: string) =>
  text.replaceAll("&amp;", "&").replaceAll("&#38;", "&").replaceAll("&quot;", '"');

/** Returns the anchors and the links of a page, read from its HTML as the build wrote it. */
export function scanPage(html: string): ScannedPage {
  const anchors = new Set([...html.matchAll(ANCHOR)].map((match) => decode(match[1] ?? "")));
  const links = [...html.matchAll(LINK)].map((match) => decode(match[1] ?? ""));
  return { anchors, links };
}
