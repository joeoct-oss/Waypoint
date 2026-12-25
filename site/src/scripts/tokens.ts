//
//  tokens.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** Reads the design tokens a script needs from the stylesheet, their one home. */

const styles = window.getComputedStyle(document.documentElement);

/** Returns a token's value as the stylesheet writes it, such as `900px`. */
const token = (name: string) => styles.getPropertyValue(name).trim();

/** Returns a time token in milliseconds, whether it is written in `s` or `ms`. */
export function milliseconds(name: string): number {
  const value = token(name);
  return Number.parseFloat(value) * (value.endsWith("ms") ? 1 : 1000);
}

/** Matches while the window has the wide layout: the bar's links in a row, no drawers. */
export const wideLayout = window.matchMedia(`(min-width: ${token("--breakpoint-md")})`);
