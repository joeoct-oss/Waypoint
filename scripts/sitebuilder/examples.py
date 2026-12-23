#
#  examples.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Writes the examples pages from the two "Five example flows" articles of the documentation.

Each example is one numbered section of the SwiftUI article and the section of the same number
in the UIKit article, so an example's words and code have one home, the article, and a page here
can't drift from it. content/site.toml names the examples and the section each one stands for;
the cards' words are in the strings file. The build fails when a section is gone.
"""

import html
import re
from dataclasses import dataclass

from .docc import Docs
from .docs import DocsWriter, crumbs, page_link
from .pages import Page, Site
from .source import BuildError, escape

SECTION_LEVEL = 3
NUMBERED = re.compile(r"^(\d+)\.\s+")


@dataclass(frozen=True)
class Example:
    """One example flow.

    Attributes:
        settings: Its table from content/site.toml.
        number: Its place among the examples, from 1.
        title: Its title, from the strings file.
        text: The sentence on its card, from the strings file.
    """

    settings: dict
    number: int
    title: str
    text: str

    @property
    def slug(self) -> str:
        """The example's address part, as in /examples/<slug>/."""
        return self.settings["slug"]

    @property
    def path(self) -> str:
        """The example's address."""
        return f"/examples/{self.slug}/"


def load_examples(site: Site) -> list[Example]:
    """Returns the examples content/site.toml names, with their words."""
    source = site.source
    return [
        Example(
            settings,
            number,
            source.text(f"examples.flows.{settings['slug']}.title"),
            source.text(f"examples.flows.{settings['slug']}.text"),
        )
        for number, settings in enumerate(source.content["examples"]["flows"], start=1)
    ]


def article_section(docs: Docs, path: str, number: int) -> list[dict]:
    """Returns the blocks of an article's section whose heading starts with a number.

    Raises:
        BuildError: The article is gone, or has no section of that number.
    """
    if path not in docs.pages:
        raise BuildError(f"content/site.toml: examples names {path}, which has no page")
    blocks = [
        block
        for section in docs.pages[path].get("primaryContentSections", [])
        if section["kind"] == "content"
        for block in section["content"]
    ]
    found: list[dict] | None = None
    for block in blocks:
        if block["type"] == "heading" and block["level"] <= SECTION_LEVEL:
            if found is not None:
                return found
            match = NUMBERED.match(block["text"])
            if block["level"] == SECTION_LEVEL and match and int(match[1]) == number:
                found = []
        elif found is not None:
            found.append(block)
    if found is None:
        raise BuildError(f"{path}: no section starts with “{number}.”, which an example stands for")
    return found


def tags(site: Site, example: Example) -> str:
    """Returns an example's tags as chips, the frameworks last."""
    source = site.source
    chips = [f'<span class="wp-chip">{source.html(f"examples.tags.{tag}")}</span>' for tag in example.settings["tags"]]
    chips.append(f'<span class="wp-chip wp-chip-quiet">{source.html("examples.frameworks")}</span>')
    return "".join(chips)


def drawing(site: Site, example: Example) -> str:
    """Returns the drawing of an example's flow."""
    return site.source.render(f"components/flows/{example.slug}")


def card(site: Site, example: Example) -> str:
    """Returns an example's card for the gallery."""
    source = site.source
    return source.render(
        "components/example-card",
        link=example.path,
        filters=" ".join(example.settings["filters"]),
        drawing=drawing(site, example),
        number=source.html("examples.flow", number=example.number),
        title=escape(example.title),
        text=escape(example.text),
        tags=tags(site, example),
    )


def filter_chips(site: Site) -> str:
    """Returns the filter chips, All first and picked."""
    source = site.source
    names = [("all", source.html("examples.all"))]
    names += [(name, source.html(f"examples.filters.{name}")) for name in source.content["examples"]["filters"]]
    return "\n".join(
        f'<button class="wp-filter-chip" type="button" data-filter="{name}" '
        f'aria-pressed="{"true" if name == "all" else "false"}">{label}</button>'
        for name, label in names
    )


def item_list(site: Site, examples: list[Example]) -> dict:
    """Returns the gallery as the list of pages a search engine reads."""
    address = site.source.address
    items = [
        {"@type": "ListItem", "position": example.number, "name": example.title, "url": address(example.path)}
        for example in examples
    ]
    return {"@type": "ItemList", "name": site.source.text("examples.title"), "itemListElement": items}


def write_index(site: Site, examples: list[Example]) -> None:
    """Writes /examples/, the gallery."""
    source = site.source
    note = source.render(
        "components/aside",
        style="note",
        label=source.html("examples.note-label"),
        content=f"<p>{source.html('examples.note')}</p>",
    )
    content = source.render(
        "pages/examples",
        filters=filter_chips(site),
        count=source.html("examples.count", count=len(examples)),
        cards="\n".join(card(site, example) for example in examples),
        note=note,
    )
    page = Page(
        path="/examples/",
        title=site.page_title(source.text("top-bar.examples")),
        description=source.text("examples.description"),
        section="examples",
        structured=(item_list(site, examples),),
        summary=source.text("examples.lead"),
    )
    site.write(page, "page", content=content)


def next_link(site: Site, example: Example, examples: list[Example]) -> str:
    """Returns the card that leads to the next example; nothing after the last one."""
    if example.number == len(examples):
        return ""
    following = examples[example.number]
    label = site.source.html("examples.next", number=following.number)
    return (
        f'<a class="wp-card examples-next" href="{following.path}"><span class="wp-label">{label}</span>'
        f"<b>{escape(following.title)}</b>{site.source.icon('arrow-right')}</a>"
    )


def facts(site: Site, example: Example, examples: list[Example]) -> str:
    """Returns the facts beside an example."""
    source = site.source
    builds_on = source.html("examples.builds-on-nothing")
    if example.number > 1:
        before = examples[example.number - 2]
        builds_on = f'<a href="{before.path}">{escape(before.title)}</a>'
    return source.render(
        "components/example-facts",
        builds_on=builds_on,
        swiftui_link=page_link(source.content["examples"]["swiftui"]),
        uikit_link=page_link(source.content["examples"]["uikit"]),
    )


def write_example(site: Site, docs: Docs, example: Example, examples: list[Example]) -> None:
    """Writes one example's page, from its section of each article."""
    source = site.source
    settings = source.content["examples"]
    versions = {}
    for name in ("swiftui", "uikit"):
        # Each version is written as the article's own page would write it, links and all.
        writer = DocsWriter(site, docs, settings[name])
        writer.code_count = 100 if name == "uikit" else 0
        versions[name] = writer.blocks(article_section(docs, settings[name], example.settings["section"]))
    content = source.render(
        "pages/example",
        number=source.html("examples.flow-of", number=example.number, count=len(examples)),
        title=escape(example.title),
        text=escape(example.text),
        tags=tags(site, example),
        drawing=drawing(site, example),
        drawing_label=source.html("examples.drawing", title=example.title),
        swiftui=versions["swiftui"],
        uikit=versions["uikit"],
        next=next_link(site, example, examples),
    )
    trail = [(source.text("top-bar.examples"), "/examples/"), (example.title, example.path)]
    article = {
        "@type": "TechArticle",
        "headline": example.title,
        "description": example.text,
        "url": source.address(example.path),
        "inLanguage": source.text("meta.language"),
        "author": {"@type": "Person", "name": source.setting("site.author")},
        "about": {"@type": "SoftwareSourceCode", "name": source.setting("site.name")},
    }
    steps = [
        {"@type": "ListItem", "position": place, "name": title, "item": source.address(html.unescape(link))}
        for place, (title, link) in enumerate(trail, start=1)
    ]
    page = Page(
        path=example.path,
        title=site.page_title(example.title),
        description=example.text,
        section="examples",
        kind="article",
        structured=(article, {"@type": "BreadcrumbList", "itemListElement": steps}),
        summary=example.text,
    )
    site.write(
        page,
        "documentation",
        navigator=navigator(site, example, examples),
        crumbs=crumbs(site, trail),
        content=content,
        rail=facts(site, example, examples),
    )


def navigator(site: Site, current: Example, examples: list[Example]) -> str:
    """Returns the side list of an example's page: every example, with the current one marked."""
    rows = []
    for example in examples:
        mark = ' aria-current="page"' if example is current else ""
        rows.append(
            f'<li><a href="{example.path}"{mark}><span class="wp-tile wp-tile-number" aria-hidden="true">'
            f"{example.number}</span><span>{escape(example.title)}</span></a></li>"
        )
    return site.source.render("components/examples-navigator", rows="\n".join(rows))


def write_examples(site: Site, docs: Docs) -> int:
    """Writes the gallery and each example's page.

    Returns:
        How many examples it wrote.
    """
    examples = load_examples(site)
    write_index(site, examples)
    for example in examples:
        write_example(site, docs, example, examples)
    return len(examples)
