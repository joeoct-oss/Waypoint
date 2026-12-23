//
//  docs.js
//  Waypoint website
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//
//  A documentation page, or an example's own page: the navigator as a drawer on small screens, its filter, which
//  reads every page's name from /documentation/filter.json the first time it is used, and
//  the mark on the list of what is on the page.
//

{
  const navigator = document.querySelector(".docs-navigator");
  const browse = document.querySelector(".docs-browse");
  const backdrop = document.querySelector(".docs-backdrop");
  const input = navigator?.querySelector(".docs-filter input");
  const tree = navigator?.querySelector(".docs-nav-list:not(.docs-nav-results)");
  const results = navigator?.querySelector(".docs-nav-results");
  const empty = navigator?.querySelector(".docs-filter-empty");
  const emptyTitle = navigator?.querySelector(".docs-filter-empty-title");
  const status = navigator?.querySelector(".docs-filter-status");
  const mostResults = 60;

  // The drawer.

  const setDrawer = (isOpen) => {
    navigator.classList.toggle("is-open", isOpen);
    backdrop.hidden = !isOpen;
    document.documentElement.classList.toggle("is-locked", isOpen);
    browse.setAttribute("aria-expanded", String(isOpen));
    (isOpen ? navigator.querySelector(".docs-navigator-close") : browse).focus();
  };

  const startDrawer = () => {
    if (!navigator || !browse || !backdrop) {
      return;
    }
    browse.addEventListener("click", () => setDrawer(true));
    backdrop.addEventListener("click", () => setDrawer(false));
    navigator.querySelector(".docs-navigator-close")?.addEventListener("click", () => setDrawer(false));
    document.addEventListener("keydown", (press) => {
      if (press.key === "Escape" && navigator.classList.contains("is-open")) {
        setDrawer(false);
      }
    });
    window.matchMedia("(min-width: 900px)").addEventListener("change", () => {
      if (navigator.classList.contains("is-open")) {
        setDrawer(false);
      }
    });
  };

  // The filter.

  let pages;

  const loadPages = async () => {
    if (!pages) {
      const reply = await fetch("/documentation/filter.json");
      pages = reply.ok ? await reply.json() : [];
    }
    return pages;
  };

  const resultRow = (page) => {
    const row = document.createElement("li");
    const link = row.appendChild(document.createElement("a"));
    const sign = link.appendChild(document.createElement("span"));
    const words = link.appendChild(document.createElement("span"));
    link.href = page.link;
    sign.className = page.letter ? `wp-tile wp-tile-${page.family}` : "wp-tile-article";
    sign.setAttribute("aria-hidden", "true");
    if (page.letter) {
      sign.textContent = page.letter;
    } else {
      sign.append(tree.querySelector(".wp-tile-article svg")?.cloneNode(true) ?? "");
    }
    words.textContent = page.title;
    if (page.inside) {
      words.appendChild(document.createElement("small")).textContent = page.inside;
    }
    return row;
  };

  // Names that start with what was typed come first, then names that hold it.
  const matches = (all, query) => {
    const starts = [];
    const holds = [];
    for (const page of all) {
      const place = page.title.toLowerCase().indexOf(query);
      if (place === 0) {
        starts.push(page);
      } else if (place > 0) {
        holds.push(page);
      }
    }
    return [...starts, ...holds];
  };

  const filter = async () => {
    const query = input.value.trim().toLowerCase();
    tree.hidden = query !== "";
    if (!query) {
      results.hidden = true;
      empty.hidden = true;
      status.textContent = "";
      return;
    }
    const found = matches(await loadPages(), query);
    if (query !== input.value.trim().toLowerCase()) {
      return;
    }
    results.replaceChildren(...found.slice(0, mostResults).map(resultRow));
    results.hidden = found.length === 0;
    empty.hidden = found.length > 0;
    emptyTitle.textContent = emptyTitle.dataset.text.replace("{query}", input.value.trim());
    status.textContent = found.length === 1 ? status.dataset.one : status.dataset.many.replace("{count}", found.length);
  };

  const startFilter = () => {
    if (!input || !tree || !results || !empty) {
      return;
    }
    // A list that can't be read leaves the filter with nothing to show, which the tree covers.
    const filterNow = () => {
      filter().catch(() => {
        tree.hidden = false;
      });
    };
    input.addEventListener("input", filterNow);
    input.addEventListener("focus", () => loadPages().catch(() => {}), { once: true });
    empty.querySelector("button")?.addEventListener("click", () => {
      input.value = "";
      filterNow();
      input.focus();
    });
    document.addEventListener("keydown", (press) => {
      const isTyping = press.target.closest?.("input, textarea, select, [contenteditable]");
      if (press.key === "/" && !isTyping && !press.metaKey && !press.ctrlKey && !press.altKey) {
        press.preventDefault();
        if (browse && browse.offsetParent !== null) {
          setDrawer(true);
        }
        input.focus();
      }
    });
  };

  // On this page: the link of the section being read is marked.

  const startRail = () => {
    const links = [...document.querySelectorAll('.docs-rail nav a[href^="#"]')];
    const headings = links.map((link) => document.getElementById(decodeURIComponent(link.hash.slice(1))));
    if (links.length === 0 || headings.includes(null)) {
      return;
    }
    const mark = () => {
      const line = window.innerHeight / 3;
      let current = 0;
      headings.forEach((heading, place) => {
        if (heading.getBoundingClientRect().top <= line) {
          current = place;
        }
      });
      links.forEach((link, place) => {
        if (place === current) {
          link.setAttribute("aria-current", "true");
        } else {
          link.removeAttribute("aria-current");
        }
      });
    };
    let isWaiting = false;
    window.addEventListener(
      "scroll",
      () => {
        if (!isWaiting) {
          isWaiting = true;
          window.requestAnimationFrame(() => {
            isWaiting = false;
            mark();
          });
        }
      },
      { passive: true },
    );
    mark();
  };

  startDrawer();
  startFilter();
  startRail();
}
