//
//  landing.js
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//
//  The start page: the Replay button plays the mark's journey again.
//

{
  const hero = document.querySelector("[data-journey]");
  const button = hero?.querySelector(".wp-replay");

  button?.addEventListener("click", () => {
    for (const animation of hero.getAnimations({ subtree: true })) {
      animation.cancel();
      animation.play();
    }
  });
}
