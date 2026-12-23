#
#  docs.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Writes the documentation pages from the data DocC made of the package's docs.

DocC's own pages show that data with an app, which a search engine reads poorly and which can't
take the site's look. This module writes the same pages as plain HTML instead, at the same
addresses, in the frame site/templates/layouts/documentation.html: the text, code, topics and
links from the data, the navigator from DocC's index, and the few words the data doesn't hold
from the strings file. It also writes /documentation/filter.json, every page's title and
address, for the navigator's filter.

It fails, naming the page, when the data holds a kind of content it doesn't know, or when a link
leads to no page of the archive, so nothing goes missing from a page unseen.
"""

import html
import json
import re
from dataclasses import replace
from urllib.parse import quote

from . import swift
from .docc import ROOT_PATH, Docs, Entry
from .pages import Page, Site
from .source import BuildError, escape

# The letter a list shows for each kind of symbol, and whether the symbol is a type.
KIND_TILES = {
    "class": ("C", "type"),
    "struct": ("S", "type"),
    "enum": ("E", "type"),
    "protocol": ("P", "type"),
    "typealias": ("T", "type"),
    "associatedtype": ("T", "type"),
    "extension": ("X", "type"),
    "method": ("M", "member"),
    "init": ("M", "member"),
    "op": ("M", "member"),
    "subscript": ("M", "member"),
    "property": ("V", "member"),
    "case": ("V", "member"),
}
ASIDE_STYLES = ("note", "tip", "important", "warning")
# The kinds of piece in a declaration that take a colour, and the class that gives it.
TOKEN_CLASSES = {
    "keyword": "keyword",
    "attribute": "keyword",
    "typeIdentifier": "type",
    "number": "number",
    "string": "string",
}
# What a browser leaves as it is in the path of an address, besides letters and digits.
URL_PATH_SAFE = "/:@!$&'()*+,;=-._~"
PAGE_HEADING = 2


def page_link(path: str) -> str:
    """Returns a page's address as an href, with the slash the site serves it under."""
    address, mark, anchor = path.partition("#")
    return html.escape(quote(address.rstrip("/"), safe=URL_PATH_SAFE) + "/" + mark + anchor)


def breakable(title: str) -> str:
    """Returns a title that can wrap after each label of a long function's name."""
    return re.sub(r"(?<=\w):(?=\S)", ":<wbr>", html.escape(title, quote=False))


class DocsWriter:
    """Writes one page's content from its data.

    Attributes:
        site: The site being built.
        docs: The package's documentation.
        path: The page's address.
        data: The page's data.
        headings: The headings written so far, as (level, text, anchor).
    """

    def __init__(self, site: Site, docs: Docs, path: str) -> None:
        """Starts the page at an address."""
        self.site = site
        self.docs = docs
        self.path = path
        self.data = docs.pages[path]
        self.headings: list[tuple[int, str, str]] = []
        self.code_count = 0

    def fail(self, problem: str) -> BuildError:
        """Returns the error that stops the build, naming the page."""
        return BuildError(f"{self.path}: {problem}")

    def word(self, key: str, **values: object) -> str:
        """Returns a word of the documentation pages from the strings file, escaped."""
        return self.site.source.html(f"docs.{key}", **values)

    # Text

    def reference(self, identifier: str) -> dict:
        """Returns what the data says about a page or name this page mentions.

        Raises:
            BuildError: The data says nothing about it, or its page isn't in the archive.
        """
        reference = self.data["references"].get(identifier)
        if reference is None:
            raise self.fail(f"DocC has no reference for {identifier}")
        url = reference.get("url", "")
        if url.startswith(f"{ROOT_PATH}/") and url.partition("#")[0] not in self.docs.pages:
            raise self.fail(f"it links to {url}, which has no page")
        return reference

    def inline_reference(self, item: dict, *, is_linked: bool) -> str:
        """Returns a mention of a page in a sentence: a symbol in the code font, a page by title.

        Args:
            item: The mention.
            is_linked: False inside a link, where the mention can't be a link of its own.
        """
        target = self.reference(item["identifier"])
        title = html.escape(target["title"], quote=False)
        if target["type"] == "unresolvable":
            return f"<code>{title}</code>"
        # A module's name reads as a name, not as code.
        if target.get("kind") == "symbol" and target.get("role") == "symbol":
            title = f"<code>{title}</code>"
        if not is_linked:
            return title
        link = escape(target["url"]) if target["type"] == "link" else page_link(target["url"])
        return f'<a href="{link}">{title}</a>'

    def inline(self, items: list[dict], *, is_linked: bool = True) -> str:
        """Returns a run of text with its code, emphasis and links.

        Raises:
            BuildError: It holds a kind of text this module doesn't know.
        """
        pieces = []
        for item in items:
            match item["type"]:
                case "text":
                    pieces.append(html.escape(item["text"], quote=False))
                case "codeVoice":
                    pieces.append(f"<code>{html.escape(item['code'], quote=False)}</code>")
                case "strong":
                    pieces.append(f"<strong>{self.inline(item['inlineContent'], is_linked=is_linked)}</strong>")
                case "emphasis":
                    pieces.append(f"<em>{self.inline(item['inlineContent'], is_linked=is_linked)}</em>")
                case "reference":
                    pieces.append(self.inline_reference(item, is_linked=is_linked))
                case kind:
                    raise self.fail(f"unknown text of kind {kind}")
        return "".join(pieces)

    def plain(self, items: list[dict]) -> str:
        """Returns a run of text without any markup, for a description."""
        return html.unescape(re.sub(r"<[^>]+>", "", self.inline(items, is_linked=False))).strip()

    # Blocks

    def heading(self, level: int, text: str, anchor: str) -> str:
        """Returns a heading, and keeps it for the list of what is on the page."""
        self.headings.append((level, text, anchor))
        return f'<h{level} id="{escape(anchor)}">{html.escape(text, quote=False)}</h{level}>'

    def code_panel(self, coloured: str, label: str) -> str:
        """Returns a panel of code with its label and its copy button."""
        self.code_count += 1
        return self.site.source.render(
            "components/code-panel",
            id=f"code-{self.code_count}",
            label=label,
            code=coloured,
            copy_label=self.site.source.html("code.copy"),
        )

    def code_listing(self, block: dict) -> str:
        """Returns a block of code from an article, coloured when it is Swift."""
        code = "\n".join(block["code"])
        if block.get("syntax") == "swift":
            return self.code_panel(swift.highlight(code), self.site.source.html("code.swift"))
        return self.code_panel(swift.plain(code), self.site.source.html("code.text"))

    def table(self, rows: list[list[list[dict]]]) -> str:
        """Returns a table whose first row names its columns."""

        def row(cells: list[list[dict]], tag: str) -> str:
            filled = (" ".join(self.inline(block["inlineContent"]) for block in cell) for cell in cells)
            return "<tr>" + "".join(f"<{tag}>{text}</{tag}>" for text in filled) + "</tr>"

        body = "".join(row(cells, "td") for cells in rows[1:])
        return (
            f'<div class="wp-table" tabindex="0" role="region" aria-label="{self.word("table")}"><table>'
            f"<thead>{row(rows[0], 'th')}</thead><tbody>{body}</tbody></table></div>"
        )

    def aside(self, block: dict) -> str:
        """Returns a note in its box, under its label.

        Raises:
            BuildError: The note has a style the site has no colour for.
        """
        if block["style"] not in ASIDE_STYLES:
            raise self.fail(f"unknown aside of style {block['style']}")
        return self.site.source.render(
            "components/aside",
            style=block["style"],
            label=escape(block.get("name", block["style"].title())),
            content=self.blocks(block["content"]),
        )

    def list_block(self, block: dict) -> str:
        """Returns a list, with or without numbers."""
        tag = "ul" if block["type"] == "unorderedList" else "ol"
        items = "".join(f"<li>{self.blocks(item['content'])}</li>" for item in block["items"])
        return f"<{tag}>{items}</{tag}>"

    def block(self, block: dict) -> str:
        """Returns one paragraph, heading, listing, list, note or table.

        Raises:
            BuildError: It is a kind of block this module doesn't know.
        """
        match block["type"]:
            case "paragraph":
                return f"<p>{self.inline(block['inlineContent'])}</p>"
            case "heading":
                return self.heading(block["level"], block["text"], block["anchor"])
            case "codeListing":
                return self.code_listing(block)
            case "unorderedList" | "orderedList":
                return self.list_block(block)
            case "aside":
                return self.aside(block)
            case "table":
                return self.table(block["rows"])
            case kind:
                raise self.fail(f"unknown content of kind {kind}")

    def blocks(self, content: list[dict]) -> str:
        """Returns paragraphs, code, lists and the rest, in order."""
        return "\n".join(self.block(block) for block in content)

    # Declarations

    def token(self, token: dict) -> str:
        """Returns one piece of a declaration, coloured, and linked when it names a type here."""
        text = html.escape(token["text"], quote=False)
        kind = TOKEN_CLASSES.get(token["kind"])
        if "identifier" in token:
            target = self.reference(token["identifier"])
            if "url" in target:
                return f'<a class="wp-code-type" href="{page_link(target["url"])}">{text}</a>'
        return f'<span class="wp-code-{kind}">{text}</span>' if kind else text

    def declaration(self, tokens: list[dict]) -> str:
        """Returns a declaration as coloured code."""
        return "".join(self.token(token) for token in tokens)

    # Topics

    def tile(self, kind: str) -> str:
        """Returns the small sign of a kind of page: a letter for a symbol, a sheet for a guide."""
        if kind in KIND_TILES:
            letter, family = KIND_TILES[kind]
            return f'<span class="wp-tile wp-tile-{family}" aria-hidden="true">{letter}</span>'
        return f'<span class="wp-tile-article" aria-hidden="true">{self.site.source.icon("article")}</span>'

    def topic(self, identifier: str) -> str:
        """Returns one row of a list of topics: the page's sign, its name and what it is about."""
        target = self.reference(identifier)
        if "url" not in target:
            return f'<li class="docs-topic docs-topic-plain"><code>{escape(target["title"])}</code></li>'
        entry = self.docs.entries.get(target["url"].partition("#")[0])
        kind = entry.kind if entry else "article"
        text = self.inline(target.get("abstract", []), is_linked=False)
        for flag in ("required", "deprecated"):
            if target.get(flag):
                text = f'<span class="wp-chip">{self.word(flag)}</span> {text}'
        title_class = "docs-topic-title is-symbol" if kind in KIND_TILES else "docs-topic-title"
        description = f'<span class="docs-topic-text">{text}</span>' if text else ""
        return (
            f'<li><a class="docs-topic" href="{page_link(target["url"])}">{self.tile(kind)}'
            f'<span class="docs-topic-body"><span class="{title_class}">{breakable(target["title"])}</span>'
            f"{description}</span></a></li>"
        )

    def topic_list(self, identifiers: list[str]) -> str:
        """Returns a list of topics."""
        rows = "\n".join(self.topic(identifier) for identifier in identifiers)
        return f'<ul class="docs-topics">\n{rows}\n</ul>'

    def topic_sections(self, key: str, title: str, anchor: str) -> str:
        """Returns one of the page's lists of pages, each group under its heading.

        Args:
            key: The data's name for the lists, such as topicSections.
            title: The heading over them.
            anchor: The heading's id.
        """
        sections = [section for section in self.data.get(key, []) if not section.get("generated")]
        if not sections:
            return ""
        pieces = [self.heading(PAGE_HEADING, title, anchor)]
        taken = {heading_anchor for _, _, heading_anchor in self.headings}
        for section in sections:
            if section.get("title"):
                own = section.get("anchor") or re.sub(r"\W+", "-", section["title"])
                # A group can share its name with a heading of the text, which has the id already.
                own = f"{anchor}-{own}" if own in taken else own
                taken.add(own)
                pieces.append(self.heading(PAGE_HEADING + 1, section["title"], own))
            pieces.append(self.topic_list(section["identifiers"]))
        return "\n".join(pieces)

    # Sections

    def parameters(self, section: dict) -> str:
        """Returns the list of a function's parameters."""
        rows = "".join(
            f"<dt><code>{escape(parameter['name'])}</code></dt><dd>{self.blocks(parameter['content'])}</dd>"
            for parameter in section["parameters"]
        )
        heading = self.heading(PAGE_HEADING, self.site.source.text("docs.parameters"), "parameters")
        return f'{heading}\n<dl class="docs-parameters">{rows}</dl>'

    def primary_section(self, section: dict) -> str:
        """Returns one of the page's own sections: declaration, parameters, mentions or text.

        Raises:
            BuildError: It is a kind of section this module doesn't know.
        """
        match section["kind"]:
            case "declarations":
                codes = [self.declaration(item["tokens"]) for item in section["declarations"]]
                return self.code_panel("\n\n".join(codes), self.site.source.html("code.declaration"))
            case "parameters":
                return self.parameters(section)
            case "mentions":
                links = [self.inline_reference({"identifier": name}, is_linked=True) for name in section["mentions"]]
                return f'<p class="docs-mentions">{self.word("mentioned-in")} {", ".join(links)}</p>'
            case "content":
                return self.blocks(section["content"])
            case kind:
                raise self.fail(f"unknown section of kind {kind}")

    def chips(self, entry: Entry) -> str:
        """Returns the small facts under a symbol's title: its module and where it is there."""
        metadata = self.data["metadata"]
        if metadata.get("role") != "symbol":
            return ""
        facts = [entry.module.title]
        facts += [f"{item['name']} {item['introducedAt']}+" for item in metadata.get("platforms", [])]
        chips = "".join(f'<span class="wp-chip">{escape(fact)}</span>' for fact in facts)
        return f'<div class="wp-chips">{chips}</div>'

    def deprecation(self) -> str:
        """Returns the warning of a symbol that is on its way out."""
        if "deprecationSummary" not in self.data:
            return ""
        note = {"style": "warning", "name": self.site.source.text("docs.deprecated")}
        return self.aside({**note, "content": self.data["deprecationSummary"]})

    def header(self) -> str:
        """Returns the top of the page: what kind of page it is, its title and its summary."""
        metadata = self.data["metadata"]
        is_symbol = metadata.get("role") == "symbol"
        family = KIND_TILES.get(metadata.get("symbolKind", ""), ("", "article"))[1]
        title_class = "docs-title is-symbol" if is_symbol else "docs-title"
        abstract = self.data.get("abstract", [])
        summary = f'<p class="wp-lead">{self.inline(abstract)}</p>' if abstract else ""
        return (
            f'<header class="docs-header"><p class="wp-eyebrow docs-kind-{family}">'
            f"{escape(metadata['roleHeading'])}</p>"
            f'<h1 class="{title_class}">{breakable(metadata["title"])}</h1>{summary}</header>'
        )

    def content(self, entry: Entry) -> str:
        """Returns the page's content: its header, its sections and its lists of pages."""
        word = self.site.source.text
        pieces = [
            self.header(),
            self.chips(entry),
            self.deprecation(),
            *(self.primary_section(section) for section in self.data.get("primaryContentSections", [])),
            self.topic_sections("topicSections", word("docs.topics"), "topics"),
            self.topic_sections(
                "defaultImplementationsSections", word("docs.default-implementations"), "default-implementations"
            ),
            self.topic_sections("relationshipsSections", word("docs.relationships"), "relationships"),
            self.topic_sections("seeAlsoSections", word("docs.see-also"), "see-also"),
        ]
        return "\n".join(piece for piece in pieces if piece)

    def rail(self) -> str:
        """Returns the list of the page's main headings, for a page with several."""
        main = [(text, anchor) for level, text, anchor in self.headings if level == PAGE_HEADING]
        if len(main) < PAGE_HEADING:
            return ""
        links = "".join(
            f'<a href="#{quote(anchor, safe=URL_PATH_SAFE)}">{html.escape(text, quote=False)}</a>'
            for text, anchor in main
        )
        label = self.word("on-this-page")
        return (
            f'<aside class="docs-rail"><nav aria-label="{label}"><p class="wp-label">{label}</p>{links}</nav></aside>'
        )


def crumbs(site: Site, trail: list[tuple[str, str]]) -> str:
    """Returns the breadcrumb: links to what the page is in, then the page's own name.

    Args:
        site: The site being built.
        trail: Each step as (title, link); the last one is the page, and gets no link.
    """
    steps = [f'<a href="{link}">{html.escape(title, quote=False)}</a>' for title, link in trail[:-1]]
    steps.append(f'<span aria-current="page">{html.escape(trail[-1][0], quote=False)}</span>')
    separator = '<span class="docs-crumb-gap" aria-hidden="true">/</span>'
    label = site.source.html("docs.breadcrumb")
    return f'<nav class="docs-crumb-trail" aria-label="{label}">{separator.join(steps)}</nav>'


def docs_crumbs(site: Site, entry: Entry | None) -> str:
    """Returns the breadcrumb of a documentation page; `entry` is None for /documentation/."""
    trail = [(site.source.text("docs.title"), f"{ROOT_PATH}/")]
    if entry is not None:
        trail += [(row.title, page_link(row.path)) for row in [*entry.ancestors(), entry]]
    return crumbs(site, trail)


def navigator_rows(writer_tile: DocsWriter, entries: list[Entry], current: Entry | None) -> str:
    """Returns a level of the navigator, with what is inside the rows the current page is in."""
    pieces = []
    group = ""
    open_rows = [*current.ancestors(), current] if current else []
    for entry in entries:
        if entry.group != group:
            group = entry.group
            pieces.append(f'<li class="docs-nav-group">{html.escape(group, quote=False)}</li>')
        mark = ' aria-current="page"' if entry is current else ""
        inside = ""
        if entry in open_rows and entry.children:
            inside = f"\n<ul>\n{navigator_rows(writer_tile, entry.children, current)}\n</ul>\n"
        pieces.append(
            f'<li><a href="{page_link(entry.path)}"{mark}>{writer_tile.tile(entry.kind)}'
            f"<span>{breakable(entry.title)}</span></a>{inside}</li>"
        )
    return "\n".join(pieces)


def navigator(site: Site, docs: Docs, writer: DocsWriter, current: Entry | None) -> str:
    """Returns the side list: each module, and the pages of the module the current page is in.

    Args:
        site: The site being built.
        docs: The package's documentation.
        writer: Any page's writer, for the signs of the rows.
        current: The page's own row; None for /documentation/.
    """
    modules = []
    for module in docs.modules:
        is_open = current is not None and current.module is module
        mark = ' aria-current="page"' if current is module else ""
        rows = f"\n<ul>\n{navigator_rows(writer, module.children, current)}\n</ul>\n" if is_open else ""
        state = "is-open" if is_open else ""
        modules.append(
            f'<li class="docs-nav-module {state}"><a href="{page_link(module.path)}"{mark}>'
            f"{site.source.icon('chevron-right')}<span>{escape(module.title)}</span></a>{rows}</li>"
        )
    return site.source.render("components/navigator", modules="\n".join(modules))


def structured(site: Site, page: Page, trail: list[tuple[str, str]], kind: str) -> tuple[dict, ...]:
    """Returns what a documentation page tells search engines: what it is and where it sits."""
    source = site.source
    article = {
        "@type": kind,
        "headline": page.title,
        "description": page.description,
        "url": source.address(page.path),
        "inLanguage": source.text("meta.language"),
        "isPartOf": {"@type": "WebSite", "name": source.setting("site.name"), "url": source.address("/")},
        "author": {"@type": "Person", "name": source.setting("site.author")},
        "about": {"@type": "SoftwareSourceCode", "name": source.setting("site.name")},
    }
    steps = [
        {"@type": "ListItem", "position": place, "name": title, "item": source.address(html.unescape(link))}
        for place, (title, link) in enumerate(trail, start=1)
    ]
    return article, {"@type": "BreadcrumbList", "itemListElement": steps}


def write_symbol_page(site: Site, docs: Docs, path: str) -> None:
    """Writes one page of the archive: a module, a guide, a symbol or a collection."""
    entry = docs.entries[path]
    writer = DocsWriter(site, docs, path)
    title = docs.title(path)
    module = entry.module.title
    abstract = writer.plain(writer.data.get("abstract", []))
    description = abstract or site.source.text("docs.fallback-description", title=title, module=module)
    name = title if module in {title, site.source.setting("site.name")} else f"{title} · {module}"
    trail = [(site.source.text("docs.title"), f"{ROOT_PATH}/")]
    trail += [(row.title, page_link(row.path)) for row in [*entry.ancestors(), entry]]
    twin = docs.twins.get(path, "")
    page = Page(
        path=html.unescape(page_link(path)),
        title=site.page_title(name),
        description=description,
        section="documentation",
        kind="article",
        canonical=html.unescape(page_link(twin)) if twin else "",
        is_listed=not twin,
        summary=abstract if docs.is_article(path) else "",
    )
    kind = "TechArticle" if docs.is_article(path) or entry.parent is None else "APIReference"
    page = replace(page, structured=structured(site, page, trail, kind))
    content = writer.content(entry)
    site.write(
        page,
        "documentation",
        navigator=navigator(site, docs, writer, entry),
        crumbs=docs_crumbs(site, entry),
        content=content,
        rail=writer.rail(),
    )


def index_content(site: Site, docs: Docs) -> str:
    """Returns the content of /documentation/: the modules, and the guides to start with."""
    source = site.source
    accents = {module["id"]: module["accent"] for module in source.content["docs"]["modules"]}
    cards = []
    for module in docs.modules:
        if module.slug not in accents:
            raise BuildError(f"content/site.toml names no docs.modules entry for {module.slug}")
        guides = sum(1 for row in module.flat() if docs.is_article(row.path))
        cards.append(
            source.render(
                "components/module-card",
                link=page_link(module.path),
                accent=accents[module.slug],
                name=escape(module.title),
                text=source.html(f"docs.modules.{module.slug}.text"),
                foot=f'<span class="wp-card-note">{source.html("docs.index.articles", count=guides)} · '
                f"{source.html(f'docs.modules.{module.slug}.note')}</span>",
            )
        )
    guides = []
    for path in source.content["docs"]["guides"]:
        if path not in docs.pages:
            raise BuildError(f"content/site.toml: docs.guides names {path}, which has no page")
        guides.append(
            source.render(
                "components/guide-row",
                link=page_link(path),
                title=escape(docs.title(path)),
                text=source.html(f"docs.guides.{path.rsplit('/', 1)[-1]}"),
            )
        )
    return source.render("pages/documentation", modules="\n".join(cards), guides="\n".join(guides))


def write_index(site: Site, docs: Docs) -> None:
    """Writes /documentation/."""
    source = site.source
    page = Page(
        path=f"{ROOT_PATH}/",
        title=site.page_title(source.text("docs.title")),
        description=source.text("docs.index.description"),
        section="documentation",
    )
    trail = [(source.text("docs.title"), f"{ROOT_PATH}/")]
    page = replace(page, structured=structured(site, page, trail, "CollectionPage"))
    writer = DocsWriter(site, docs, ROOT_PATH)
    site.write(
        page,
        "documentation",
        navigator=navigator(site, docs, writer, None),
        crumbs=docs_crumbs(site, None),
        content=index_content(site, docs),
        rail="",
    )


def write_filter(site: Site, docs: Docs) -> None:
    """Writes the list the navigator's filter reads: every page's title, address and sign."""
    rows = []
    for entry in (row for module in docs.modules for row in module.flat()):
        if entry.path in docs.twins:
            continue
        rows.append(
            {
                "title": entry.title,
                "link": html.unescape(page_link(entry.path)),
                "letter": KIND_TILES.get(entry.kind, ("", ""))[0],
                "family": KIND_TILES.get(entry.kind, ("", "article"))[1],
                "inside": " / ".join(above.title for above in entry.ancestors()),
            }
        )
    listing = json.dumps(rows, ensure_ascii=False, separators=(",", ":"))
    (site.folder / ROOT_PATH.strip("/") / "filter.json").write_text(listing, encoding="utf-8")


def write_docs(site: Site, docs: Docs) -> int:
    """Writes every documentation page, and the list the navigator's filter reads.

    Returns:
        How many pages it wrote.
    """
    write_index(site, docs)
    for path in docs.pages:
        if path != ROOT_PATH:
            write_symbol_page(site, docs, path)
    write_filter(site, docs)
    return len(docs.pages)
