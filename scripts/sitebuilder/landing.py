#
#  landing.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Writes the pages that aren't built from DocC's data.

They are the landing page, the tutorials overview and the page a wrong address gets. Their words
come from the strings file, and their order and links from content/site.toml.
"""

from . import swift
from .docc import Docs
from .docs import page_link
from .pages import Page, Site
from .source import SITE, BuildError, escape


def section_head(site: Site, key: str) -> str:
    """Returns the head of a landing section, from the eyebrow, title and lead at a strings key."""
    source = site.source
    return source.render(
        "components/section-head",
        eyebrow=source.html(f"{key}.eyebrow"),
        title=source.html(f"{key}.title"),
        lead=source.html(f"{key}.lead"),
    )


def feature_cards(site: Site) -> str:
    """Returns the cards of what the package covers."""
    source = site.source
    cards = [
        source.render(
            "components/feature-card",
            link=escape(feature["link"]),
            icon=source.icon(feature["icon"]),
            title=source.html(f"landing.features.{feature['id']}.title"),
            text=source.html(f"landing.features.{feature['id']}.text"),
        )
        for feature in source.content["landing"]["features"]
    ]
    return "\n".join(cards)


def module_cards(site: Site, docs: Docs) -> str:
    """Returns the landing page's card for each module of the documentation."""
    source = site.source
    accents = {module["id"]: module["accent"] for module in source.content["docs"]["modules"]}
    cards = []
    for module in docs.modules:
        more = source.html(f"landing.modules.{module.slug}.more")
        cards.append(
            source.render(
                "components/module-card",
                link=page_link(module.path),
                accent=accents[module.slug],
                name=escape(module.title),
                text=source.html(f"landing.modules.{module.slug}.text"),
                foot=f'<span class="wp-card-more"><span>{more}</span>{source.icon("arrow-right")}</span>',
            )
        )
    return "\n".join(cards)


def snippet_tabs(site: Site) -> tuple[str, str]:
    """Returns the example's tabs and their panels of code, the first one picked.

    Raises:
        BuildError: A snippet's file is missing from content/snippets.
    """
    source = site.source
    tabs = []
    panels = []
    for place, snippet in enumerate(source.content["landing"]["snippets"]):
        path = SITE / "content" / "snippets" / snippet["file"]
        if not path.is_file():
            raise BuildError(f"content/snippets has no {snippet['file']}")
        code = path.read_text(encoding="utf-8").rstrip("\n")
        coloured = swift.highlight(code) if path.suffix == ".swift" else swift.plain(code)
        name = snippet["name"] or source.text("landing.snippets.console")
        tab_id = f"tab-{snippet['id']}"
        panel_id = f"panel-{snippet['id']}"
        picked = "true" if place == 0 else "false"
        focus = "" if place == 0 else ' tabindex="-1"'
        tabs.append(
            f'<button type="button" role="tab" id="{tab_id}" aria-controls="{panel_id}" '
            f'aria-selected="{picked}"{focus}>{source.html(f"landing.snippets.{snippet['id']}")}</button>'
        )
        hidden = "" if place == 0 else " hidden"
        panels.append(
            f'<div class="wp-window-panel" role="tabpanel" id="{panel_id}" aria-labelledby="{tab_id}"{hidden}>'
            f'<p class="wp-window-file">{escape(name)}</p>'
            f'<pre class="wp-code"><code>{coloured}</code></pre></div>'
        )
    return "\n".join(tabs), "\n".join(panels)


def journey_mark(site: Site, label_key: str) -> str:
    """Returns the large drawing of the mark, with what it shows in words."""
    return site.source.render("components/journey-mark", label=site.source.html(label_key))


def landing_structured(site: Site) -> tuple[dict, ...]:
    """Returns what the landing page tells search engines: the site, and the package it is about."""
    source = site.source
    home = source.address("/")
    author = {"@type": "Person", "name": source.setting("site.author"), "url": source.setting("site.author-address")}
    website = {
        "@type": "WebSite",
        "@id": f"{home}#website",
        "name": source.setting("site.name"),
        "url": home,
        "description": source.text("meta.description"),
        "inLanguage": source.text("meta.language"),
        "author": author,
    }
    package = {
        "@type": "SoftwareSourceCode",
        "@id": f"{home}#package",
        "name": source.setting("site.name"),
        "description": source.text("meta.description"),
        "url": home,
        "codeRepository": source.setting("site.repository"),
        "programmingLanguage": source.setting("site.language"),
        "runtimePlatform": source.setting("site.systems"),
        "license": source.setting("site.licence-address"),
        "author": author,
    }
    return website, package


def write_landing(site: Site, docs: Docs) -> None:
    """Writes the landing page."""
    source = site.source
    tabs, panels = snippet_tabs(site)
    install_copy = source.render(
        "components/copy-button", id="package-address", copy_label=source.html("landing.install-copy")
    )
    content = source.render(
        "pages/landing",
        install_copy=install_copy,
        journey=journey_mark(site, "landing.mark"),
        features_head=section_head(site, "landing.covers"),
        features=feature_cards(site),
        modules_head=section_head(site, "landing.modules"),
        modules=module_cards(site, docs),
        example_head=section_head(site, "landing.example"),
        tabs=tabs,
        panels=panels,
        learn_head=section_head(site, "landing.learn"),
    )
    page = Page(
        path="/",
        title=source.text("meta.title"),
        description=source.text("meta.description"),
        section="landing",
        structured=landing_structured(site),
    )
    site.write(page, "page", content=content)


def tutorial_chapters(site: Site) -> str:
    """Returns the tutorials' chapters, each tutorial in its planned state."""
    source = site.source
    chapters = []
    number = 0
    for place, chapter in enumerate(source.content["tutorials"]["chapters"], start=1):
        rows = []
        for tutorial in chapter["tutorials"]:
            number += 1
            rows.append(
                source.render(
                    "components/tutorial-planned",
                    number=str(number),
                    title=source.html(f"tutorials.list.{tutorial}.title"),
                    text=source.html(f"tutorials.list.{tutorial}.text"),
                )
            )
        chapters.append(
            source.render(
                "components/tutorial-chapter",
                number=source.html("tutorials.chapter", number=place),
                title=source.html(f"tutorials.chapters.{chapter['id']}.title"),
                text=source.html(f"tutorials.chapters.{chapter['id']}.text"),
                tutorials="\n".join(rows),
            )
        )
    return "\n".join(chapters)


def write_tutorials(site: Site) -> None:
    """Writes the tutorials overview, with every tutorial marked as planned."""
    source = site.source
    status = source.render(
        "components/aside",
        style="note",
        label=source.html("tutorials.status-label"),
        content=f"<p>{source.html('tutorials.status')}</p>",
    )
    content = source.render(
        "pages/tutorials",
        journey=journey_mark(site, "tutorials.mark"),
        status=status,
        chapters=tutorial_chapters(site),
    )
    page = Page(
        path="/tutorials/waypoint/",
        title=site.page_title(source.text("top-bar.tutorials")),
        description=source.text("tutorials.description"),
        section="tutorials",
    )
    site.write(page, "page", content=content)


def write_not_found(site: Site) -> None:
    """Writes the page a wrong address gets, which the host serves as /404.html."""
    source = site.source
    page = Page(
        path="/404.html",
        title=site.page_title(source.text("not-found.title")),
        description=source.text("not-found.description"),
        section="not-found",
        is_listed=False,
    )
    site.write(page, "page", content=source.render("pages/not-found"))
