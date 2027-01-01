//
//  appearance.ts
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

/**
 * The appearance: night, day or the system's. The head sets it before the first paint
 * (components/chrome/AppearanceStart.astro); this keeps the choice and shows it on the bar's
 * switch and the menu's three buttons. It holds no words: a button carries its labels.
 */

import { appearanceKey } from "@/config/site";

const schemes = ["dark", "light", "auto"] as const;
type Scheme = (typeof schemes)[number];

const root = document.documentElement;
const systemIsDay = window.matchMedia("(prefers-color-scheme: light)");
const switches = document.querySelectorAll<HTMLElement>("[data-appearance-switch]");
const choices = document.querySelectorAll<HTMLElement>("[data-appearance]");
const themeColour = document.querySelector<HTMLMetaElement>('meta[name="theme-color"]');

function show(scheme: Scheme): void {
  const isDay = scheme === "light" || (scheme === "auto" && systemIsDay.matches);
  root.dataset.scheme = scheme;
  root.dataset.theme = isDay ? "day" : "night";
  if (themeColour) {
    themeColour.content = (isDay ? themeColour.dataset.day : themeColour.dataset.night) ?? "";
  }
  for (const button of switches) {
    const label = isDay ? button.dataset.labelNight : button.dataset.labelDay;
    button.setAttribute("aria-label", label ?? "");
  }
  for (const button of choices) {
    button.setAttribute("aria-pressed", String(button.dataset.appearance === scheme));
  }
}

function choose(scheme: Scheme): void {
  try {
    window.localStorage.setItem(appearanceKey, scheme);
  } catch {
    // Storage is blocked: the choice lasts for this page.
  }
  show(scheme);
}

const current = () => (root.dataset.scheme ?? "dark") as Scheme;

show(current());
for (const button of switches) {
  button.addEventListener("click", () => choose(root.dataset.theme === "day" ? "dark" : "light"));
}
for (const button of choices) {
  button.addEventListener("click", () => choose(button.dataset.appearance as Scheme));
}
systemIsDay.addEventListener("change", () => show(current()));
window.addEventListener("storage", (change) => {
  // Another tab wrote it, so it can be anything: a value that names no appearance is left alone.
  const scheme = schemes.find((each) => each === change.newValue);
  if (change.key === appearanceKey && scheme) show(scheme);
});
