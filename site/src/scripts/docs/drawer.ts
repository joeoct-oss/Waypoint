//
//  drawer.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** The navigator as a drawer on a small screen: the Browse button opens it over the page. */

import { wideLayout } from "../tokens";

const navigator = document.querySelector<HTMLElement>("[data-navigator]");
const browse = document.querySelector<HTMLElement>("[data-navigator-open]");
const close = navigator?.querySelector<HTMLElement>("[data-navigator-close]");
const backdrop = document.querySelector<HTMLElement>("[data-navigator-backdrop]");

const isOpen = () => navigator?.hasAttribute("data-open") ?? false;

/** Opens or shuts the drawer, and moves the focus to where the reader goes on from. */
export function setDrawer(open: boolean): void {
  if (!navigator || !browse || !backdrop) return;
  navigator.toggleAttribute("data-open", open);
  backdrop.hidden = !open;
  document.documentElement.classList.toggle("overflow-hidden", open);
  browse.setAttribute("aria-expanded", String(open));
  (open ? close : browse)?.focus();
}

/** Returns whether the page shows the navigator as a drawer just now. */
export function hasDrawer(): boolean {
  return browse !== null && browse.offsetParent !== null;
}

browse?.addEventListener("click", () => setDrawer(true));
backdrop?.addEventListener("click", () => setDrawer(false));
close?.addEventListener("click", () => setDrawer(false));
document.addEventListener("keydown", (press) => {
  if (press.key === "Escape" && isOpen()) setDrawer(false);
});
// The wide layout has no drawer, so a window made wide shuts it.
wideLayout.addEventListener("change", () => {
  if (isOpen()) setDrawer(false);
});
