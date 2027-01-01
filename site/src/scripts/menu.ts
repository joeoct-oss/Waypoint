//
//  menu.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** The menu of small screens: a panel over the page that the bar's menu button opens. */

import { wideLayout } from "./tokens";

const bar = document.querySelector<HTMLElement>("[data-top-bar]");
const button = bar?.querySelector<HTMLElement>("[data-menu-button]");
const menu = bar?.querySelector<HTMLElement>("[data-menu]");

if (bar && button && menu) {
  const isOpen = () => button.getAttribute("aria-expanded") === "true";

  const setOpen = (open: boolean) => {
    bar.toggleAttribute("data-menu-open", open);
    document.documentElement.classList.toggle("overflow-hidden", open);
    button.setAttribute("aria-expanded", String(open));
    const label = open ? button.dataset.labelClose : button.dataset.labelOpen;
    button.setAttribute("aria-label", label ?? "");
  };

  button.addEventListener("click", () => setOpen(!isOpen()));
  menu.addEventListener("click", (click) => {
    if ((click.target as Element).closest("a")) setOpen(false);
  });
  document.addEventListener("keydown", (press) => {
    if (press.key === "Escape" && isOpen()) {
      setOpen(false);
      button.focus();
    }
  });
  // The panel covers the page, so it closes when the keyboard moves on to what is under it.
  bar.addEventListener("focusout", ({ relatedTarget }) => {
    if (isOpen() && relatedTarget && !bar.contains(relatedTarget as Node)) setOpen(false);
  });
  // The wide layout has no panel, so a window made wide closes it.
  wideLayout.addEventListener("change", () => setOpen(false));

  // The bar turns to glass once the page has scrolled.
  const showScroll = () => bar.toggleAttribute("data-scrolled", window.scrollY > 0);
  window.addEventListener("scroll", showScroll, { passive: true });
  showScroll();
}
