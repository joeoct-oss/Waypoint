#
#  build.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Builds the whole site into a folder, from the site folder and DocC's archive."""

import shutil
import sys
from pathlib import Path

from . import answers, docs, examples, finish, landing, selfcheck
from .docc import load_docs
from .pages import Site
from .source import SITE, BuildError, Source

# What the site folder holds for the build alone, and the site doesn't serve.
BUILD_INPUTS = ("templates", "strings", "content", "icons", "README.md")


def copy_files(folder: Path) -> None:
    """Copies the site folder's own files into the built site, without the build's inputs."""
    if folder.exists():
        shutil.rmtree(folder)
    shutil.copytree(SITE, folder, ignore=shutil.ignore_patterns(*BUILD_INPUTS))


def build(archive: Path, folder: Path) -> str:
    """Builds the site.

    Args:
        archive: The archive DocC built of the package's documentation.
        folder: Where the site is written; what it held before is removed.

    Returns:
        A line on what was built.

    Raises:
        BuildError: The site can't be built; the message names the file or the page.
    """
    copy_files(folder)
    site = Site(Source.load(), folder)
    package = load_docs(archive)
    landing.write_landing(site, package)
    docs_count = docs.write_docs(site, package)
    example_count = examples.write_examples(site, package)
    landing.write_tutorials(site)
    landing.write_not_found(site)
    listed = answers.write_sitemap(site)
    answers.check_robots(site)
    answers.write_llms(site, package)
    links, hashed = finish.finish(folder)
    return (
        f"Built {len(site.pages)} pages in {folder}: {docs_count} of documentation, {example_count} examples. "
        f"The sitemap lists {listed}. Checked {links} links; hashed {hashed} files."
    )


def main(arguments: list[str]) -> int:
    """Builds the site from the archive into the folder, or checks the build's own promises.

    Returns:
        0 when the site is built or every promise holds, 1 otherwise.
    """
    if arguments == ["--self-check"]:
        return selfcheck.run()
    if len(arguments) != 2:
        print("usage: build-site-pages.py <archive> <site folder> | --self-check", file=sys.stderr)
        return 1
    try:
        print(build(Path(arguments[0]), Path(arguments[1])))
    except BuildError as error:
        print(f"error: {error}", file=sys.stderr)
        return 1
    return 0
