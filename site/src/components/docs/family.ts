//
//  family.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import type { Family } from "@/docc";

/** The colour of each kind of page: a guide's, a type's and a member's. */
export const familyColours: Record<Family, string> = {
  article: "text-link",
  type: "text-aurora",
  member: "text-accent",
};
