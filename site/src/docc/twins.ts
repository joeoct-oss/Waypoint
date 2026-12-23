//
//  twins.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import type { Entry } from "./entries";
import type { RawPage } from "./raw";

/**
 * Returns the path of the module a symbol is declared in, read from Swift's id of it. The id
 * spells each name with its length in front, so "12WaypointCore" marks that module.
 */
export function declaringModule(symbol: string, modules: Entry[]): string | undefined {
  const places = modules
    .map((module) => ({ at: symbol.indexOf(`${module.title.length}${module.title}`), module }))
    .filter((place) => place.at >= 0)
    .sort((one, other) => one.at - other.at);
  return places[0]?.module.path;
}

/**
 * Returns, for each page that shows another module's symbol again, that symbol's own page.
 *
 * A module that exports another one lists the other's symbols as its own, each with a page.
 * Swift's id of a symbol names the module it is declared in, so the page under that module
 * is its home.
 */
export function findTwins(pages: Map<string, RawPage>, modules: Entry[]): Map<string, string> {
  const homes = new Map<string, string>();
  for (const [path, page] of pages) {
    const symbol = page.metadata.externalID ?? "";
    const home = declaringModule(symbol, modules);
    if (home && path.startsWith(home + "/") && !homes.has(symbol)) {
      homes.set(symbol, path);
    }
  }
  const twins = new Map<string, string>();
  for (const [path, page] of pages) {
    const home = homes.get(page.metadata.externalID ?? "");
    if (home && home !== path) {
      twins.set(path, home);
    }
  }
  return twins;
}
