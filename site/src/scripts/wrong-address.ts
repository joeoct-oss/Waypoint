//
//  wrong-address.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** The page a wrong address gets shows the address that was asked for. */

const address = document.querySelector<HTMLElement>("[data-wrong-address]");

if (address) {
  address.textContent = window.location.pathname;
  address.hidden = false;
}
