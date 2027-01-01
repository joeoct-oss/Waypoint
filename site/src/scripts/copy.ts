//
//  copy.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/** Copy buttons. Each names the element whose text it copies, and says whether it could. */

import { milliseconds } from "./tokens";

const copiedFor = milliseconds("--speed-copied");

/** Copies text, and returns whether the browser let it. */
async function copy(text: string): Promise<boolean> {
  try {
    await navigator.clipboard.writeText(text);
    return true;
  } catch {
    return false;
  }
}

for (const button of document.querySelectorAll<HTMLElement>("[data-copy-target]")) {
  const status = button.querySelector('[role="status"]');
  let reset: number | undefined;

  button.addEventListener("click", async () => {
    const source = document.getElementById(button.dataset.copyTarget ?? "");
    const isCopied = await copy(source?.textContent ?? "");
    button.toggleAttribute("data-copied", isCopied);
    button.toggleAttribute("data-copy-failed", !isCopied);
    const label = isCopied ? button.dataset.copiedLabel : button.dataset.failedLabel;
    if (status) status.textContent = label ?? "";
    window.clearTimeout(reset);
    reset = window.setTimeout(() => {
      button.removeAttribute("data-copied");
      button.removeAttribute("data-copy-failed");
      if (status) status.textContent = "";
    }, copiedFor);
  });
}
