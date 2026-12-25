//
//  icons.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import arrowRight from "@/assets/icons/arrow-right.svg";
import article from "@/assets/icons/article.svg";
import check from "@/assets/icons/check.svg";
import chevronDown from "@/assets/icons/chevron-down.svg";
import chevronRight from "@/assets/icons/chevron-right.svg";
import clock from "@/assets/icons/clock.svg";
import close from "@/assets/icons/close.svg";
import copy from "@/assets/icons/copy.svg";
import external from "@/assets/icons/external.svg";
import flows from "@/assets/icons/flows.svg";
import github from "@/assets/icons/github.svg";
import link from "@/assets/icons/link.svg";
import log from "@/assets/icons/log.svg";
import menu from "@/assets/icons/menu.svg";
import moon from "@/assets/icons/moon.svg";
import replay from "@/assets/icons/replay.svg";
import route from "@/assets/icons/route.svg";
import search from "@/assets/icons/search.svg";
import sidebar from "@/assets/icons/sidebar.svg";
import stack from "@/assets/icons/stack.svg";
import sun from "@/assets/icons/sun.svg";
import system from "@/assets/icons/system.svg";
import test from "@/assets/icons/test.svg";

/** Every icon of the site, by the name a component asks for it with. */
export const icons = {
  "arrow-right": arrowRight,
  article,
  check,
  "chevron-down": chevronDown,
  "chevron-right": chevronRight,
  clock,
  close,
  copy,
  external,
  flows,
  github,
  link,
  log,
  menu,
  moon,
  replay,
  route,
  search,
  sidebar,
  stack,
  sun,
  system,
  test,
};

export type IconName = keyof typeof icons;
