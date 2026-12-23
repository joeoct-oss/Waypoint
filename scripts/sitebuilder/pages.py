#
#  pages.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Writes a page into the site folder, in its frame, and keeps the list of what was written.

Every page goes through `Site.write`, so each one gets the same head, top bar and foot, and the
sitemap, /llms.txt and the link check all read one list.
"""

import json
import re
from dataclasses import dataclass, field
from pathlib import Path

from .source import SITE, BuildError, Source, escape

SECTION_LINKS = {
    "documentation": "/documentation/",
    "tutorials": "/tutorials/waypoint/",
    "examples": "/examples/",
}
# The pages that stand under the night sky.
SKY_SECTIONS = frozenset(("landing", "tutorials", "not-found"))


@dataclass(frozen=True)
class Page:
    """One page of the site.

    Attributes:
        path: Its address, with the slash at its end, such as /examples/.
        title: Its title in the browser's tab and in search results, as plain text.
        description: One or two sentences on what it holds, for search results.
        section: Which stylesheet and script it loads, and which link of the top bar it marks.
        kind: What a link preview calls it: website or article.
        structured: What it tells search engines about itself, as schema.org objects.
        canonical: The address of the page that says the same, when this one repeats it.
        is_listed: Whether the sitemap lists it.
        summary: The line /llms.txt shows for it; empty when it isn't listed there.
    """

    path: str
    title: str
    description: str
    section: str
    kind: str = "website"
    structured: tuple[dict, ...] = ()
    canonical: str = ""
    is_listed: bool = True
    summary: str = ""


@dataclass
class Site:
    """The site being built: where it is written, what it is written from, and its pages.

    Attributes:
        source: The words, settings and templates.
        folder: The folder the site is written into.
        pages: Every page written so far.
    """

    source: Source
    folder: Path
    pages: list[Page] = field(default_factory=list)

    def mark(self, name: str) -> str:
        """Returns the small drawing of the mark; each copy on a page needs its own name."""
        return self.source.render("components/mark", id=name)

    def structured(self, objects: tuple[dict, ...]) -> str:
        """Returns schema.org objects as the JSON-LD script a search engine reads."""
        if not objects:
            return ""
        graph = {"@context": "https://schema.org", "@graph": list(objects)}
        data = json.dumps(graph, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
        return f'<script type="application/ld+json">{data}</script>'

    def section_script(self, section: str) -> str:
        """Returns the script tag of a section that has a script of its own."""
        if not (SITE / "js" / f"{section}.js").is_file():
            return ""
        return f'<script src="/js/{section}.js" defer></script>'

    def head_values(self, page: Page) -> dict[str, str]:
        """Returns what components/head.html and the frames ask for, for one page."""
        night, day = self.source.page_colours()
        return {
            "title": escape(page.title),
            "description": escape(page.description),
            "canonical": escape(self.source.address(page.canonical or page.path)),
            "section": page.section,
            "kind": page.kind,
            "night": night,
            "day": day,
            "social": escape(self.source.address(str(self.source.setting("site.social-card")))),
            "structured": self.structured(page.structured),
            "section_script": self.section_script(page.section),
            "mark": self.mark("bar"),
            "mark_foot": self.mark("foot"),
            "sky": "wp-sky" if page.section in SKY_SECTIONS else "",
        }

    def write(self, page: Page, layout: str, **values: str) -> None:
        """Writes one page, in its frame, at its address.

        Args:
            page: The page.
            layout: The frame, as its name under site/templates/layouts.
            **values: What the frame's own slots stand for, already HTML.

        Raises:
            BuildError: The frame asks for something that wasn't given, or the top bar has no
                link to the page's section.
        """
        filled = self.source.render(f"layouts/{layout}", **self.head_values(page), **values)
        link = SECTION_LINKS.get(page.section)
        if link:
            filled, count = re.subn(rf'<a href="{link}"', rf'<a aria-current="page" href="{link}"', filled, count=1)
            if count == 0:
                raise BuildError(f"{page.path}: the top bar has no link to {link}")
        target = self.folder / page.path.strip("/") / "index.html"
        if page.path.endswith(".html"):
            target = self.folder / page.path.strip("/")
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text("<!doctype html>\n" + filled + "\n", encoding="utf-8")
        self.pages.append(page)

    def page_title(self, page: str) -> str:
        """Returns a page's title with the site's name after it."""
        return self.source.text("meta.page-title", page=page)
