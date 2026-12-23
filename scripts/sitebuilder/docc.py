#
#  docc.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Reads the archive DocC builds of the package's documentation.

DocC reads the sources and the articles, resolves their links, and writes what each page says as
JSON, with an index of how the pages nest. This module reads both: each page's data by its
address, and the index as rows that know what they are inside.
"""

import json
from collections.abc import Iterator
from dataclasses import dataclass, field
from pathlib import Path

from .source import BuildError

ROOT_PATH = "/documentation"


@dataclass(eq=False)
class Entry:
    """One row of DocC's index, and the page it leads to.

    Attributes:
        title: The row's text.
        path: The page's address, without the slash at its end.
        kind: DocC's word for the page, such as class, article or module.
        group: The heading the row stands under; empty when there is none.
        parent: The row this one is inside; None for a module.
        children: The rows inside this one.
    """

    title: str
    path: str
    kind: str
    group: str
    parent: "Entry | None"
    children: list["Entry"] = field(default_factory=list)

    @property
    def module(self) -> "Entry":
        """The module the page belongs to."""
        root = self
        while root.parent is not None:
            root = root.parent
        return root

    @property
    def slug(self) -> str:
        """The last part of the page's address."""
        return self.path.rsplit("/", 1)[-1]

    def ancestors(self) -> list["Entry"]:
        """Returns the rows this one is inside, the module first."""
        found: list[Entry] = []
        above = self.parent
        while above is not None:
            found.insert(0, above)
            above = above.parent
        return found

    def flat(self) -> Iterator["Entry"]:
        """Yields this row and every row inside it, in order."""
        yield self
        for child in self.children:
            yield from child.flat()


@dataclass
class Docs:
    """The package's documentation, as DocC built it.

    Attributes:
        pages: Each page's data, by its address without the slash at its end.
        modules: The modules' rows, in the index's order.
        entries: Every row, by its page's address.
        twins: The address of the page that says the same, for each page of a module that only
            shows another module's symbol again.
    """

    pages: dict[str, dict]
    modules: list[Entry]
    entries: dict[str, Entry]
    twins: dict[str, str]

    def title(self, path: str) -> str:
        """Returns a page's title."""
        return self.pages[path]["metadata"]["title"]

    def is_article(self, path: str) -> bool:
        """Returns whether a page is a guide, written by hand, and not a symbol's page."""
        return self.pages[path]["metadata"].get("role") == "article"


def read_entries(nodes: list[dict], parent: Entry | None, titles: dict[str, str]) -> list[Entry]:
    """Returns the index's rows of one level, with the rows inside each."""
    entries: list[Entry] = []
    group = ""
    for node in nodes:
        if node["type"] == "groupMarker":
            group = node["title"]
            continue
        path = node["path"]
        entry = Entry(titles.get(path) or node["title"], path, node["type"], group, parent)
        entry.children = read_entries(node.get("children", []), entry, titles)
        entries.append(entry)
    return entries


def unlisted_entry(address: str, pages: dict[str, dict], entries: dict[str, Entry]) -> Entry:
    """Adds the row of a page that DocC's index leaves out, inside the page that lists it.

    The index leaves out some members of extensions with constraints.

    Raises:
        BuildError: The page is in no page the index lists.
    """
    page = pages[address]
    above = page["references"][page["hierarchy"]["paths"][0][-1]]["url"]
    if above not in entries:
        raise BuildError(f"{address}: neither it nor {above}, which it is in, is in DocC's index")
    parent = entries[above]
    identifier = page["identifier"]["url"]
    sections = pages[above].get("topicSections", [])
    group = next((section["title"] for section in sections if identifier in section["identifiers"]), "")
    metadata = page["metadata"]
    entry = Entry(metadata["title"], address, metadata.get("symbolKind", "article"), group, parent)
    places = [place for place, row in enumerate(parent.children) if row.group == group]
    parent.children.insert(places[-1] + 1 if places else len(parent.children), entry)
    return entry


def read_pages(data: Path) -> dict[str, dict]:
    """Returns each page's data by its address.

    Raises:
        BuildError: The archive holds no documentation.
    """
    pages = {}
    for path in [data / "documentation.json", *sorted((data / "documentation").rglob("*.json"))]:
        if not path.is_file():
            raise BuildError(f"{path} is missing: run scripts/build-site.sh docs first")
        address = "/" + path.relative_to(data).with_suffix("").as_posix()
        pages[address] = json.loads(path.read_text(encoding="utf-8"))
    return pages


def declaring_module(symbol: str, names: dict[str, str]) -> str | None:
    """Returns the path of the module a symbol is declared in, read from Swift's id of it.

    The id spells each name with its length in front, so "12WaypointCore" marks that module.
    """
    places = {symbol.find(f"{len(name)}{name}"): path for name, path in names.items()}
    found = [place for place in places if place >= 0]
    return places[min(found)] if found else None


def find_twins(pages: dict[str, dict], modules: list[Entry]) -> dict[str, str]:
    """Returns, for each page that shows another module's symbol again, that symbol's own page.

    A module that exports another one lists the other's symbols as its own, each with a page.
    Swift's id of a symbol names the module it is declared in, so the page under that module
    is its home.
    """
    names = {module.title: module.path for module in modules}
    homes: dict[str, str] = {}
    for address, page in pages.items():
        symbol = page["metadata"].get("externalID", "")
        home = declaring_module(symbol, names)
        if home and address.startswith(home + "/"):
            homes.setdefault(symbol, address)
    twins = {}
    for address, page in pages.items():
        home = homes.get(page["metadata"].get("externalID", ""))
        if home and home != address:
            twins[address] = home
    return twins


def load_docs(archive: Path) -> Docs:
    """Reads the archive.

    Raises:
        BuildError: The archive holds no documentation, or its index names no module.
    """
    pages = read_pages(archive / "data")
    titles = {address: page["metadata"]["title"] for address, page in pages.items()}
    index = json.loads((archive / "index" / "index.json").read_text(encoding="utf-8"))
    roots = [node for node in index["interfaceLanguages"]["swift"] if node.get("path") == ROOT_PATH]
    modules = read_entries(roots[0].get("children", []), None, titles) if roots else []
    if not modules:
        raise BuildError(f"{archive}: DocC's index names no module under {ROOT_PATH}")
    # A symbol can stand under two headings; its first row is the one its page marks.
    entries: dict[str, Entry] = {}
    for module in modules:
        for entry in module.flat():
            entries.setdefault(entry.path, entry)
    for address in sorted(pages.keys() - entries.keys() - {ROOT_PATH}):
        entries[address] = unlisted_entry(address, pages, entries)
    return Docs(pages, modules, entries, find_twins(pages, modules))
