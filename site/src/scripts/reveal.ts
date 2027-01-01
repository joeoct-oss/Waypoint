//
//  reveal.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** Sections marked `reveal` show once, when enough of them is in view. */

/** How much of a section is in view when it shows, or of the window when that is smaller. */
const SHOWN_AT = 0.3;

/** How much of a section comes into view between two looks at it: one part in a hundred. */
const LOOKS = Array.from({ length: 101 }, (_, part) => part / 100);

function isInView(entry: IntersectionObserverEntry): boolean {
  const { isIntersecting, boundingClientRect, intersectionRect } = entry;
  const whole = Math.min(boundingClientRect.height, window.innerHeight);
  return isIntersecting && intersectionRect.height >= whole * SHOWN_AT;
}

const sections = document.querySelectorAll(".reveal");
const lessMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

if (lessMotion) {
  for (const section of sections) section.classList.add("is-shown");
} else {
  const watcher = new IntersectionObserver(
    (entries) => {
      for (const entry of entries.filter(isInView)) {
        entry.target.classList.add("is-shown");
        watcher.unobserve(entry.target);
      }
    },
    { threshold: LOOKS },
  );
  for (const section of sections) watcher.observe(section);
}
