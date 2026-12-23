#
#  selfcheck.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Checks the promises the site build makes, on small made-up sites.

Each case names one promise and builds what it needs in a temporary folder, so it needs no
archive and runs anywhere: `python3 -I scripts/build-site-pages.py --self-check`.
"""

import html
import re
import tempfile
from collections.abc import Callable
from pathlib import Path

from . import finish, swift
from .docc import Entry, find_twins
from .source import BuildError, Source


def write_site(folder: Path, files: dict[str, str]) -> None:
    """Writes a made-up built site: each file at its path."""
    for name, text in files.items():
        path = folder / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")


def fails(action: Callable[[], object], words: str) -> bool:
    """Returns whether an action stops the build with a message that holds the words."""
    try:
        action()
    except BuildError as error:
        return words in str(error)
    return False


def broken_link_stops_the_build(folder: Path) -> bool:
    """A link to a page the site doesn't have stops the build, naming the page and the link."""
    write_site(folder, {"index.html": '<a href="/guide/">Guide</a>'})
    return fails(lambda: finish.check_links(folder), "index.html: the link /guide/ leads to no page")


def missing_heading_stops_the_build(folder: Path) -> bool:
    """A link to a heading its page doesn't have stops the build."""
    write_site(folder, {"index.html": '<a href="/guide/#steps">Steps</a>', "guide/index.html": '<h2 id="start"></h2>'})
    return fails(lambda: finish.check_links(folder), "names no heading of its page")


def good_links_pass(folder: Path) -> bool:
    """Links to pages, headings and files the site has are counted and pass."""
    write_site(
        folder,
        {
            "index.html": '<a href="/guide/#it&#x27;s">Guide</a><a href="https://example.com/x">Out</a>',
            "guide/index.html": '<h2 id="it&#x27;s"></h2><a href="/">Start</a>',
        },
    )
    return finish.check_links(folder) == 2


def changed_file_gets_a_new_address(folder: Path) -> bool:
    """A stylesheet's address holds a hash of its content, and every page links the new address."""
    page = '<link rel="stylesheet" href="/css/waypoint.css">'
    addresses = []
    for rules in ("a { color: red; }", "a { color: blue; }"):
        site = folder / rules[11:14]
        write_site(site, {"index.html": page, "css/waypoint.css": rules, "css/parts/unused.css": ""})
        finish.finish(site)
        built = (site / "index.html").read_text(encoding="utf-8")
        name = next((site / "css").glob("waypoint.*.css")).name
        if f'href="/css/{name}"' not in built:
            return False
        addresses.append(name)
    return addresses[0] != addresses[1]


def stylesheet_parts_are_joined(folder: Path) -> bool:
    """A stylesheet's parts end up inside it, without comments, and strings keep their spaces."""
    write_site(
        folder,
        {
            "css/waypoint.css": '@import "parts/tokens.css";\na::before { content: "a  /* b */"; }\n',
            "css/parts/tokens.css": "/* The tokens. */\n:root { --wp-bg: #000; }\n",
        },
    )
    finish.join_stylesheets(folder)
    finish.shrink_stylesheets(folder)
    styles = (folder / "css/waypoint.css").read_text(encoding="utf-8")
    return styles == ':root{--wp-bg:#000}a::before{content:"a  /* b */"}\n' and not (folder / "css/parts").exists()


def exported_symbol_has_one_home(_: Path) -> bool:
    """A symbol a module exports again has its home under the module that declares it."""
    core = Entry("WaypointCore", "/documentation/waypointcore", "module", "", None)
    renderers = Entry("Waypoint", "/documentation/waypoint", "module", "", None)
    router = {"metadata": {"externalID": "s:12WaypointCore11StackRouterC"}}
    drawer = {"metadata": {"externalID": "s:8Waypoint0A4RootV"}}
    pages = {
        "/documentation/waypoint/stackrouter": router,
        "/documentation/waypointcore/stackrouter": router,
        "/documentation/waypoint/waypointroot": drawer,
    }
    twins = find_twins(pages, [core, renderers])
    return twins == {"/documentation/waypoint/stackrouter": "/documentation/waypointcore/stackrouter"}


def swift_code_keeps_its_text(_: Path) -> bool:
    """Colouring Swift code changes none of its text, and escapes what HTML would read."""
    code = 'let route = Route<Int>(id: 42) // a "note" & more\n'
    coloured = swift.highlight(code)
    shown = html.unescape(re.sub(r"</?span[^>]*>", "", coloured))
    return shown == code and "<Int>" not in coloured


def empty_slot_stops_the_build(_: Path) -> bool:
    """A template slot nothing was given for stops the build, naming the template and the slot."""
    source = Source.load()
    return fails(lambda: source.render("components/module-card", link="/"), "module-card.html: nothing was given for")


CASES = (
    broken_link_stops_the_build,
    missing_heading_stops_the_build,
    good_links_pass,
    changed_file_gets_a_new_address,
    stylesheet_parts_are_joined,
    exported_symbol_has_one_home,
    swift_code_keeps_its_text,
    empty_slot_stops_the_build,
)


def run() -> int:
    """Runs every case.

    Returns:
        0 when every promise holds, 1 otherwise.
    """
    failed = []
    for case in CASES:
        with tempfile.TemporaryDirectory() as folder:
            if not case(Path(folder)):
                failed.append(case)
    for case in failed:
        print(f"FAILED: {case.__doc__}")
    print(f"{len(CASES) - len(failed)} of {len(CASES)} cases passed.")
    return 1 if failed else 0
