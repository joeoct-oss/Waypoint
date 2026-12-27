//
//  links.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

export const DOCS_ROOT = "/documentation";

/** What a browser leaves as it is in the path of an address, besides letters and digits. */
const unsafe = /[^A-Za-z0-9/:@!$&'()*+,;=\-._~]/gu;

/** Returns an address without the slashes at its end. */
function withoutEndSlashes(address: string): string {
  let end = address.length;
  while (end > 0 && address[end - 1] === "/") end -= 1;
  return address.slice(0, end);
}

/** Returns a page's address as a link, with the slash the site serves it under. */
export function pageHref(path: string): string {
  const [address = "", anchor] = path.split("#", 2);
  const link = withoutEndSlashes(address).replace(unsafe, encodeURIComponent) + "/";
  return anchor === undefined ? link : `${link}#${anchor}`;
}

/** Returns the link to what a reference names: a page of the site, or an address as it is. */
export function referenceHref(type: string, url: string): string {
  return type === "link" ? url : pageHref(url);
}

/** Returns DocC's address of a page from its link: no slash at its end, nothing encoded. */
export function pagePath(href: string): string {
  return withoutEndSlashes(decodeURIComponent(href.split("#", 1)[0] ?? ""));
}

/** Returns an id as a link to it on the same page. */
export function anchorHref(anchor: string): string {
  return "#" + anchor.replace(unsafe, encodeURIComponent);
}
