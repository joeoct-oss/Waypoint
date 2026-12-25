//
//  journey.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** The start page's Replay button plays the mark's journey, and the hero's lines, again. */

const hero = document.querySelector("[data-journey]");

hero?.querySelector("[data-replay]")?.addEventListener("click", () => {
  for (const animation of hero.getAnimations({ subtree: true })) {
    animation.cancel();
    animation.play();
  }
});
