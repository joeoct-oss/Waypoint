//
//  theme-colour.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import day from "@/styles/day.css?raw";
import night from "@/styles/theme.css?raw";

/** Returns the page colour a stylesheet sets, which the tokens are the one home of. */
function pageColour(stylesheet: string): string {
  const found = /--color-page:\s*([^;\s][^;]*);/.exec(stylesheet)?.[1];
  if (!found) throw new Error("the tokens name no --color-page");
  return found;
}

/** The colour a browser gives its own bars around the page, night and day. */
export const themeColour = { night: pageColour(night), day: pageColour(day) };
