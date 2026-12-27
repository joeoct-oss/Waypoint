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
  links: Set<string>;
}

const ANCHOR = /\sid="([^"]+)"/g;
const LINK = /<a\s[^>]*?(?<=\s)href="([^"]*)"/g;

/** The characters the build writes as a code inside an attribute. */
const CODES: Record<string, string> = { "&amp;": "&", "&#38;": "&", "&quot;": '"', "&#34;": '"' };
const CODE = /&(?:amp|#38|quot|#34);/g;

/**
 * Returns an attribute's value as text of its own. A match is a view into the page it was
 * found in, which would keep the whole page in memory for as long as the value is kept.
 */
function valueOf(match: RegExpMatchArray): string {
  const text = (match[1] ?? "").replace(CODE, (code) => CODES[code] ?? code);
  return Buffer.from(text).toString();
}

/** Returns the anchors and the links of a page, read from its HTML as the build wrote it. */
export function scanPage(html: string): ScannedPage {
  return {
    anchors: new Set([...html.matchAll(ANCHOR)].map(valueOf)),
    links: new Set([...html.matchAll(LINK)].map(valueOf)),
  };
}
