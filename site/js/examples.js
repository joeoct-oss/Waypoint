//
//  examples.js
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//
//  The examples list: the chips show the flows about one subject, and the count follows.
//

{
  const chips = [...document.querySelectorAll("[data-filter]")];
  const cards = [...document.querySelectorAll(".examples-card")];
  const count = document.querySelector(".examples-count");
  const empty = document.querySelector(".examples-empty");

  const show = (filter) => {
    let shown = 0;
    for (const card of cards) {
      const isShown = filter === "all" || card.dataset.filters.split(" ").includes(filter);
      card.hidden = !isShown;
      shown += Number(isShown);
    }
    for (const chip of chips) {
      if (chip.hasAttribute("aria-pressed")) {
        chip.setAttribute("aria-pressed", String(chip.dataset.filter === filter));
      }
    }
    if (count) {
      count.textContent = shown === 1 ? count.dataset.one : count.dataset.many.replace("{count}", shown);
    }
    if (empty) {
      empty.hidden = shown > 0;
    }
  };

  for (const chip of chips) {
    chip.addEventListener("click", () => show(chip.dataset.filter));
  }
}
