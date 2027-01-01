//
//  reveal.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** Sections marked `reveal` show once, when a third of them is in view. */

/** How much of a section is in view when it shows. */
const SHOWN_AT = 0.3;

const sections = document.querySelectorAll(".reveal");
const lessMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

if (lessMotion) {
  for (const section of sections) section.classList.add("is-shown");
} else {
  const watcher = new IntersectionObserver(
    (entries) => {
      for (const entry of entries.filter((each) => each.intersectionRatio >= SHOWN_AT)) {
        entry.target.classList.add("is-shown");
        watcher.unobserve(entry.target);
      }
    },
    { threshold: SHOWN_AT },
  );
  for (const section of sections) watcher.observe(section);
}
