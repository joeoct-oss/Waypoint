//
//  listed.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import { loadArchive } from "./archive";
import { pagePath } from "./links";

/**
 * Returns whether a page belongs in the sitemap. A page that only shows another module's
 * symbol again names that symbol's own page as its canonical address, and stays out.
 */
export function isListed(address: string): boolean {
  return !loadArchive().twins.has(pagePath(new URL(address).pathname));
}
