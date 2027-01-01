//
//  copy.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** Copy buttons. Each names the element whose text it copies, and says so when it has. */

import { milliseconds } from "./tokens";

const copiedFor = milliseconds("--speed-copied");

for (const button of document.querySelectorAll<HTMLElement>("[data-copy-target]")) {
  const status = button.querySelector('[role="status"]');
  let reset: number | undefined;

  button.addEventListener("click", async () => {
    const source = document.getElementById(button.dataset.copyTarget ?? "");
    try {
      await navigator.clipboard.writeText(source?.textContent ?? "");
    } catch {
      return;
    }
    button.toggleAttribute("data-copied", true);
    if (status) status.textContent = button.dataset.copiedLabel ?? "";
    window.clearTimeout(reset);
    reset = window.setTimeout(() => {
      button.toggleAttribute("data-copied", false);
      if (status) status.textContent = "";
    }, copiedFor);
  });
}
