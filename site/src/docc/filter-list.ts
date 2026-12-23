//
//  filter-list.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import type { Archive } from "./archive";
import { ancestors, flat } from "./entries";
import { signOf, type Family } from "./kinds";
import { pageHref } from "./links";

/** One page as the navigator's filter knows it. */
export interface FilterPage {
  title: string;
  href: string;
  letter: string;
  family: Family;
  /** The pages it is inside, as one line. */
  inside: string;
}

/**
 * Returns the list the navigator's filter reads: every page's title, address and sign. A page
 * that only shows another module's symbol again stays out, so a name is found once.
 */
export function filterList(archive: Archive): FilterPage[] {
  return archive.modules
    .flatMap(flat)
    .filter((entry) => !archive.twins.has(entry.path))
    .map((entry) => ({
      title: entry.title,
      href: pageHref(entry.path),
      ...signOf(entry.kind),
      inside: ancestors(entry)
        .map((above) => above.title)
        .join(" / "),
    }));
}
