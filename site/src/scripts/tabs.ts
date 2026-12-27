//
//  tabs.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** Tabs. The arrow keys move between the tabs of a list, Home and End to its ends. */

function select(tabs: HTMLElement[], chosen: HTMLElement | undefined): void {
  for (const tab of tabs) {
    const isChosen = tab === chosen;
    tab.setAttribute("aria-selected", String(isChosen));
    tab.tabIndex = isChosen ? 0 : -1;
    const panel = document.getElementById(tab.getAttribute("aria-controls") ?? "");
    if (panel) panel.hidden = !isChosen;
  }
}

for (const list of document.querySelectorAll<HTMLElement>('[role="tablist"]')) {
  const tabs = [...list.querySelectorAll<HTMLElement>('[role="tab"]')];
  select(tabs, tabs.find((tab) => tab.getAttribute("aria-selected") === "true") ?? tabs[0]);

  list.addEventListener("click", (click) => {
    const tab = (click.target as Element).closest<HTMLElement>('[role="tab"]');
    if (tab) select(tabs, tab);
  });

  list.addEventListener("keydown", (press) => {
    const place = tabs.indexOf(document.activeElement as HTMLElement);
    const steps: Record<string, number> = {
      ArrowRight: place + 1,
      ArrowLeft: place - 1,
      Home: 0,
      End: tabs.length - 1,
    };
    const step = steps[press.key];
    if (place < 0 || step === undefined) return;
    press.preventDefault();
    const next = tabs[(step + tabs.length) % tabs.length];
    select(tabs, next);
    next?.focus();
  });
}
