//
//  rail.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** On this page: the link of the section being read is marked as the page scrolls. */

const links = [...document.querySelectorAll<HTMLAnchorElement>('[data-rail] a[href^="#"]')];
const headings = links.map((link) =>
  document.getElementById(decodeURIComponent(link.hash.slice(1))),
);

function mark(): void {
  // The section being read is the last one whose heading has passed a third of the window.
  const line = window.innerHeight / 3;
  const current = headings.findLastIndex((heading) => heading!.getBoundingClientRect().top <= line);
  links.forEach((link, place) => {
    if (place === Math.max(current, 0)) link.setAttribute("aria-current", "location");
    else link.removeAttribute("aria-current");
  });
}

if (links.length > 0 && !headings.includes(null)) {
  let isWaiting = false;
  const markSoon = () => {
    if (isWaiting) return;
    isWaiting = true;
    window.requestAnimationFrame(() => {
      isWaiting = false;
      mark();
    });
  };
  window.addEventListener("scroll", markSoon, { passive: true });
  mark();
}
