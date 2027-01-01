//
//  example-filters.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** The examples list: the chips show the flows about one subject, and the count follows. */

const chips = [...document.querySelectorAll<HTMLElement>("[data-filter]")];
const cards = [...document.querySelectorAll<HTMLElement>("[data-example]")];
const count = document.querySelector<HTMLElement>("[data-example-count]");
const empty = document.querySelector<HTMLElement>("[data-example-empty]");

function show(filter: string): void {
  for (const card of cards) {
    card.hidden = filter !== "all" && !(card.dataset.filters ?? "").split(" ").includes(filter);
  }
  for (const chip of chips.filter((each) => each.hasAttribute("aria-pressed"))) {
    chip.setAttribute("aria-pressed", String(chip.dataset.filter === filter));
  }
  const shown = cards.filter((card) => !card.hidden).length;
  if (count) {
    const many = (count.dataset.many ?? "").replace("{count}", String(shown));
    count.textContent = shown === 1 ? (count.dataset.one ?? "") : many;
  }
  if (empty) empty.hidden = shown > 0;
}

for (const chip of chips) {
  chip.addEventListener("click", () => show(chip.dataset.filter ?? "all"));
}
