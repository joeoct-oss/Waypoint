#
#  finish.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Finishes the built site: checks its links, then makes its files small and lasting.

- Every link from a page to a page or a file of the site must lead somewhere, and every anchor
  to a heading that is there; the build fails naming the page and the link.
- Each stylesheet's `@import "parts/..."` line gives way to that file, so a page loads one
  shared stylesheet and one of its own.
- Stylesheets lose their comments and spare spaces.
- The site's own fonts, stylesheets and scripts get a hash of their content in their name, so a
  browser can keep them for good (site/_headers), and a changed file has a new address.
"""

import hashlib
import html
import re
import shutil
from pathlib import Path
from urllib.parse import unquote

from .source import BuildError

CSS_IMPORT = re.compile(r'^@import "(parts/[a-z-]+\.css)";\n', re.MULTILINE)
FILE_COMMENT = re.compile(r"\A\s*/\*.*?\*/\s*", re.DOTALL)
# A comment, or a quoted string, which is the group: one can hold what looks like the other.
DOUBLE_QUOTED = r'"(?:\\.|[^"\\])*"'
SINGLE_QUOTED = r"'(?:\\.|[^'\\])*'"
CSS_COMMENT_OR_STRING = re.compile(rf"/\*.*?\*/|({DOUBLE_QUOTED}|{SINGLE_QUOTED})", re.DOTALL)
OWN_FILE = re.compile(r'(?<=")/(?:fonts|css|js)/[^"?#]+(?=")')
LINK = re.compile(r'<(?:a|link)\b[^>]*?\shref="([^"]*)"')
ELEMENT_ID = re.compile(r'\sid="([^"]*)"')


def join_stylesheets(site: Path) -> None:
    """Puts each imported part in its stylesheet, then removes the parts.

    Raises:
        BuildError: A stylesheet imports a part that isn't there.
    """
    folder = site / "css"
    for path in sorted(folder.glob("*.css")):

        def part(statement: re.Match[str]) -> str:
            source = folder / statement[1]
            if not source.is_file():
                raise BuildError(f"a stylesheet imports {statement[1]}, which isn't in site/css")
            return FILE_COMMENT.sub("", source.read_text(encoding="utf-8"))

        path.write_text(CSS_IMPORT.sub(part, path.read_text(encoding="utf-8")), encoding="utf-8")
    shutil.rmtree(folder / "parts")


def shrink_rules(rules: str) -> str:
    """Takes the space that means nothing, and each last semicolon, out of CSS with no string in it.

    The space before a colon stays: "a :hover" and "a:hover" aren't the same selector.
    """
    rules = re.sub(r"\s+", " ", rules)
    rules = re.sub(r" ?([{};,]) ?", r"\1", rules)
    return rules.replace(": ", ":").replace(";}", "}")


def shrink_stylesheets(site: Path) -> None:
    """Takes the comments and the spare spaces out of every stylesheet."""
    for path in site.glob("css/*.css"):
        styles = CSS_COMMENT_OR_STRING.sub(lambda found: found[1] or "", path.read_text(encoding="utf-8"))
        # With one group, every second piece is a string, which stays as it is.
        pieces = CSS_COMMENT_OR_STRING.split(styles)
        pieces[::2] = [shrink_rules(rules) for rules in pieces[::2]]
        path.write_text("".join(pieces).strip() + "\n", encoding="utf-8")


def hash_names(site: Path) -> int:
    """Renames the site's own fonts, stylesheets and scripts after their content, in every link too.

    Fonts go first, since a stylesheet that names a renamed font has new content too.

    Returns:
        How many files it renamed.
    """
    renamed: dict[str, str] = {}

    def with_new_names(text: str) -> str:
        return OWN_FILE.sub(lambda link: renamed.get(link[0], link[0]), text)

    for pattern in ("fonts/*.woff2", "css/*.css", "js/*.js"):
        for path in sorted(site.glob(pattern)):
            if path.suffix != ".woff2":
                path.write_text(with_new_names(path.read_text(encoding="utf-8")), encoding="utf-8")
            digest = hashlib.sha256(path.read_bytes()).hexdigest()[:8]
            target = path.with_name(f"{path.stem}.{digest}{path.suffix}")
            path.rename(target)
            renamed[f"/{path.relative_to(site).as_posix()}"] = f"/{target.relative_to(site).as_posix()}"
    for path in site.rglob("*.html"):
        path.write_text(with_new_names(path.read_text(encoding="utf-8")), encoding="utf-8")
    return len(renamed)


def target_file(site: Path, address: str) -> Path:
    """Returns the file the host serves for an address of the site."""
    path = site / unquote(address).lstrip("/")
    return path / "index.html" if address.endswith("/") else path


def element_ids(page: Path, ids: dict[Path, set[str]]) -> set[str]:
    """Returns the ids of a page's elements, read once for the whole check."""
    if page not in ids:
        ids[page] = {html.unescape(found) for found in ELEMENT_ID.findall(page.read_text(encoding="utf-8"))}
    return ids[page]


def link_fault(site: Path, page: Path, link: str, ids: dict[Path, set[str]]) -> str | None:
    """Returns what is wrong with one link of a page to the site itself, or None."""
    address, _, anchor = link.partition("#")
    if address and not address.startswith("/"):
        return "doesn't start at the site's root"
    target = target_file(site, address) if address else page
    if not target.is_file():
        return "leads to no page"
    if anchor and target.suffix == ".html" and html_id(anchor) not in element_ids(target, ids):
        return "names no heading of its page"
    return None


def check_page_links(site: Path, page: Path, ids: dict[Path, set[str]]) -> int:
    """Checks the links of one page to the site itself.

    Returns:
        How many links it checked.

    Raises:
        BuildError: A link leads to no file, or to no element with the anchor's id.
    """
    links = {html.unescape(found) for found in LINK.findall(page.read_text(encoding="utf-8"))}
    own = [link for link in links if "://" not in link and not link.startswith("mailto:")]
    for link in own:
        fault = link_fault(site, page, link, ids)
        if fault:
            raise BuildError(f"{page.relative_to(site)}: the link {link} {fault}")
    return len(own)


def html_id(anchor: str) -> str:
    """Returns the id an anchor of a link looks for."""
    return unquote(anchor)


def check_links(site: Path) -> int:
    """Checks every link from a page to the site itself.

    Returns:
        How many links it checked.
    """
    ids: dict[Path, set[str]] = {}
    return sum(check_page_links(site, page, ids) for page in sorted(site.rglob("*.html")))


def finish(site: Path) -> tuple[int, int]:
    """Checks the links, then joins, shrinks and renames the site's own files.

    Returns:
        How many links it checked and how many files it renamed.
    """
    links = check_links(site)
    join_stylesheets(site)
    shrink_stylesheets(site)
    return links, hash_names(site)
