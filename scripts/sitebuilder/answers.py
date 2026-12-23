#
#  answers.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Writes what search and answer engines read beside the pages themselves.

- /sitemap.xml lists every page a search engine should know, by its full address.
- /llms.txt is a plain summary of the site for answer engines, with its guides and examples
  and a line on each: the format of llmstxt.org.
- /robots.txt is a file of the site folder, which lets every crawler in and points to the
  sitemap; the build only checks that it names the sitemap's real address.

A page that only repeats another one, and the page a wrong address gets, are in none of them.
"""

from xml.sax.saxutils import escape as xml_escape

from .docc import Docs
from .docs import page_link
from .pages import Page, Site
from .source import BuildError


def write_sitemap(site: Site) -> int:
    """Writes /sitemap.xml.

    Returns:
        How many pages it lists.
    """
    addresses = sorted(site.source.address(page.path) for page in site.pages if page.is_listed)
    rows = "\n".join(f"  <url><loc>{xml_escape(address)}</loc></url>" for address in addresses)
    sitemap = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
        f"{rows}\n</urlset>\n"
    )
    (site.folder / "sitemap.xml").write_text(sitemap, encoding="utf-8")
    return len(addresses)


def check_robots(site: Site) -> None:
    """Checks that /robots.txt points to the sitemap at the site's own address.

    Raises:
        BuildError: The file is missing, or names another address.
    """
    path = site.folder / "robots.txt"
    line = f"Sitemap: {site.source.address('/sitemap.xml')}"
    if not path.is_file() or line not in path.read_text(encoding="utf-8").splitlines():
        raise BuildError(f"site/robots.txt must hold the line “{line}”")


def link_line(site: Site, title: str, path: str, summary: str) -> str:
    """Returns one link of /llms.txt, with the line on what it leads to."""
    line = f"- [{title}]({site.source.address(path)})"
    return f"{line}: {summary}" if summary else line


def guide_lines(site: Site, docs: Docs, pages: dict[str, Page]) -> list[str]:
    """Returns a link for every guide, in the order the documentation lists them."""
    lines = []
    for module in docs.modules:
        for entry in module.flat():
            path = page_link(entry.path)
            if docs.is_article(entry.path) and path in pages and pages[path].is_listed:
                lines.append(link_line(site, entry.title, path, pages[path].summary))
    return lines


def write_llms(site: Site, docs: Docs) -> None:
    """Writes /llms.txt."""
    source = site.source
    pages = {page.path: page for page in site.pages}
    examples = [page for page in site.pages if page.path.startswith("/examples/") and page.summary]
    modules = [
        link_line(site, module.title, page_link(module.path), source.text("answers.module-line", module=module.title))
        for module in docs.modules
    ]
    more = [
        link_line(site, source.text("answers.sitemap"), "/sitemap.xml", ""),
        f"- [{source.text('answers.repository')}]({source.setting('site.repository')})",
    ]
    sections = [
        f"# {source.setting('site.name')}",
        f"> {source.text('answers.summary')}",
        f"## {source.text('answers.facts-title')}",
        "\n".join(f"- {fact}" for fact in source.strings["answers"]["facts"]),
        f"## {source.text('answers.guides-title')}",
        "\n".join(guide_lines(site, docs, pages)),
        f"## {source.text('answers.examples-title')}",
        "\n".join(link_line(site, page.title.split(" · ")[0], page.path, page.summary) for page in examples),
        f"## {source.text('answers.modules-title')}",
        "\n".join(modules),
        f"## {source.text('answers.more-title')}",
        "\n".join(more),
    ]
    (site.folder / "llms.txt").write_text("\n\n".join(sections) + "\n", encoding="utf-8")
