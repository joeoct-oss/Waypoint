//
//  site.js
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//
//  What every page does: the appearance (night, day or the system's), the menu of small
//  screens, copy buttons, tabs, sections that show as they come into view, and the bar's
//  glass once the page has scrolled. The script holds no words: it reads each label it swaps
//  from a data- attribute of the element. The appearance is first set in the head, before
//  the first paint (templates/components/appearance.html); the same storage key is used here.
//

{
  const root = document.documentElement;
  const storageKey = "developer.setting.preferredColorScheme";
  const systemIsDay = window.matchMedia("(prefers-color-scheme: light)");
  const lessMotion = window.matchMedia("(prefers-reduced-motion: reduce)");

  // Appearance.

  const showAppearance = (scheme) => {
    const isDay = scheme === "light" || (scheme === "auto" && systemIsDay.matches);
    root.dataset.scheme = scheme;
    root.dataset.theme = isDay ? "day" : "night";
    const colours = document.querySelector("script[data-night]")?.dataset;
    const themeColour = document.querySelector('meta[name="theme-color"]');
    if (colours && themeColour) {
      themeColour.content = isDay ? colours.day : colours.night;
    }
    for (const button of document.querySelectorAll(".wp-appearance-switch")) {
      button.setAttribute("aria-label", isDay ? button.dataset.labelNight : button.dataset.labelDay);
    }
    for (const button of document.querySelectorAll("[data-appearance]")) {
      button.setAttribute("aria-pressed", String(button.dataset.appearance === scheme));
    }
  };

  const chooseAppearance = (scheme) => {
    try {
      window.localStorage.setItem(storageKey, scheme);
    } catch {
      // Storage is blocked: the choice lasts for this page.
    }
    showAppearance(scheme);
  };

  const startAppearance = () => {
    showAppearance(root.dataset.scheme ?? "dark");
    for (const button of document.querySelectorAll(".wp-appearance-switch")) {
      button.addEventListener("click", () => chooseAppearance(root.dataset.theme === "day" ? "dark" : "light"));
    }
    for (const button of document.querySelectorAll("[data-appearance]")) {
      button.addEventListener("click", () => chooseAppearance(button.dataset.appearance));
    }
    systemIsDay.addEventListener("change", () => showAppearance(root.dataset.scheme));
    window.addEventListener("storage", (change) => {
      if (change.key === storageKey && change.newValue) {
        showAppearance(change.newValue);
      }
    });
  };

  // The menu of small screens.

  const startMenu = () => {
    const bar = document.querySelector(".wp-top-bar");
    const button = bar?.querySelector(".wp-menu-button");
    const menu = bar?.querySelector(".wp-menu");
    if (!button || !menu) {
      return;
    }
    const wide = window.matchMedia("(min-width: 900px)");
    const setOpen = (isOpen) => {
      bar.classList.toggle("is-menu-open", isOpen);
      root.classList.toggle("is-locked", isOpen);
      button.setAttribute("aria-expanded", String(isOpen));
      button.setAttribute("aria-label", isOpen ? button.dataset.labelClose : button.dataset.labelOpen);
    };
    button.addEventListener("click", () => setOpen(button.getAttribute("aria-expanded") !== "true"));
    menu.addEventListener("click", (click) => {
      if (click.target.closest("a")) {
        setOpen(false);
      }
    });
    document.addEventListener("keydown", (press) => {
      if (press.key === "Escape" && button.getAttribute("aria-expanded") === "true") {
        setOpen(false);
        button.focus();
      }
    });
    wide.addEventListener("change", () => setOpen(false));
  };

  // Copy buttons. Each names the element whose text it copies, and says so when it has.

  const startCopyButtons = () => {
    for (const button of document.querySelectorAll(".wp-copy[data-copy-target]")) {
      const status = button.querySelector('[role="status"]');
      let reset;
      button.addEventListener("click", async () => {
        const source = document.getElementById(button.dataset.copyTarget);
        try {
          await navigator.clipboard.writeText(source?.textContent ?? "");
        } catch {
          return;
        }
        button.classList.add("is-copied");
        status.textContent = button.dataset.copied;
        window.clearTimeout(reset);
        reset = window.setTimeout(() => {
          button.classList.remove("is-copied");
          status.textContent = "";
        }, 1500);
      });
    }
  };

  // Tabs. The arrow keys move between the tabs of a list, Home and End to its ends.

  const selectTab = (tabs, chosen) => {
    for (const tab of tabs) {
      const isChosen = tab === chosen;
      tab.setAttribute("aria-selected", String(isChosen));
      tab.tabIndex = isChosen ? 0 : -1;
      document.getElementById(tab.getAttribute("aria-controls")).hidden = !isChosen;
    }
  };

  const startTabs = () => {
    for (const list of document.querySelectorAll('[role="tablist"]')) {
      const tabs = [...list.querySelectorAll('[role="tab"]')];
      selectTab(tabs, tabs.find((tab) => tab.getAttribute("aria-selected") === "true") ?? tabs[0]);
      list.addEventListener("click", (click) => {
        const tab = click.target.closest('[role="tab"]');
        if (tab) {
          selectTab(tabs, tab);
        }
      });
      list.addEventListener("keydown", (press) => {
        const place = tabs.indexOf(document.activeElement);
        const steps = { ArrowRight: place + 1, ArrowLeft: place - 1, Home: 0, End: tabs.length - 1 };
        if (place < 0 || !(press.key in steps)) {
          return;
        }
        press.preventDefault();
        const next = tabs[(steps[press.key] + tabs.length) % tabs.length];
        selectTab(tabs, next);
        next.focus();
      });
    }
  };

  // Sections show once, when a third of them is in view.

  const startReveals = () => {
    const sections = document.querySelectorAll(".wp-reveal");
    if (lessMotion.matches || !("IntersectionObserver" in window)) {
      for (const section of sections) {
        section.classList.add("is-shown");
      }
      return;
    }
    const watcher = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) {
            entry.target.classList.add("is-shown");
            watcher.unobserve(entry.target);
          }
        }
      },
      { threshold: 0.3 },
    );
    for (const section of sections) {
      watcher.observe(section);
    }
  };

  // The bar turns to glass once the page has scrolled.

  const startBar = () => {
    const bar = document.querySelector(".wp-top-bar");
    if (!bar) {
      return;
    }
    const update = () => bar.classList.toggle("is-scrolled", window.scrollY > 0);
    window.addEventListener("scroll", update, { passive: true });
    update();
  };

  startAppearance();
  startMenu();
  startCopyButtons();
  startTabs();
  startReveals();
  startBar();
}
