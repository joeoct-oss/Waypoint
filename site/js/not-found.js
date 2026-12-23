//
//  not-found.js
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//
//  The page a wrong address gets: it shows the address that was asked for.
//

{
  const address = document.querySelector(".wp-not-found-address");

  if (address) {
    address.textContent = window.location.pathname;
    address.hidden = false;
  }
}
