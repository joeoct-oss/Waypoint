#!/usr/bin/env python3
#
#  check-allowed-actions.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""
Fails when a workflow uses an action that the organisation's Actions allow list doesn't hold.
GitHub doesn't start such a workflow at all: its run shows no job and no log, so it reads as a
hang. The cloud can't read the organisation's setting, so .github/allowed-actions.txt is the
copy this script checks against, and each change to the setting changes the copy too.

Every `uses:` in .github/workflows and .github/actions is checked, except a local `./` one.
An entry matches the way GitHub matches it: `*` stands for any text, so `owner/repo@*` allows
that action at any version, `owner/*` every action of that owner, and `actions/cache@*` doesn't
allow `actions/cache/restore`, which needs its own entry.

`--self-check` checks the matching on made-up workflows and exits.

Usage: scripts/check-allowed-actions.py
       scripts/check-allowed-actions.py --self-check
"""

import fnmatch
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIST = ROOT / ".github" / "allowed-actions.txt"
FOLDERS = [ROOT / ".github" / "workflows", ROOT / ".github" / "actions"]
# A step's or a job's `uses:`, quoted or not, with any comment after it.
USES = re.compile(r"""^\s*(?:-\s+)?uses:\s*["']?([^"'\s#]+)""", re.M)
# `owner/*`, or `owner/repo@ref` with an optional path after the repo; the ref may be `*`.
ENTRY = re.compile(r"^[\w.-]+/(?:\*|[\w.-]+(?:/[\w.*/-]+)?@\S+)$")


def read_entries(text):
    """The entries in an allow list, and an error for each line that isn't one."""
    entries, errors = [], []
    for number, line in enumerate(text.splitlines(), 1):
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if ENTRY.match(line):
            entries.append(line)
        else:
            errors.append(f"line {number}: '{line}' isn't 'owner/repo@version' or 'owner/*'")
    return entries, errors


def used_actions(text):
    """Every action a workflow file uses, leaving out local ones."""
    return [action for action in USES.findall(text) if not action.startswith("./")]


def is_allowed(action, entries):
    """Whether one of the entries allows the action, as GitHub decides it."""
    return any(fnmatch.fnmatchcase(action, entry) for entry in entries)


def blocked(files, entries):
    """(file, action) for each use that no entry allows."""
    return [
        (name, action)
        for name, text in files
        for action in used_actions(text)
        if not is_allowed(action, entries)
    ]


def workflow_files():
    """(path relative to the repo, text) for each workflow and action file."""
    paths = sorted(
        path
        for folder in FOLDERS
        if folder.is_dir()
        for path in folder.rglob("*")
        if path.suffix in (".yml", ".yaml")
    )
    return [(str(path.relative_to(ROOT)), path.read_text(encoding="utf-8")) for path in paths]


def self_check():
    entries, errors = read_entries(
        "# a comment\n\nactions/checkout@*\nactions/cache/restore@*\nmonalisa/*\n"
        "pinned/action@v2\nnot an entry\n"
    )
    assert entries == ["actions/checkout@*", "actions/cache/restore@*", "monalisa/*", "pinned/action@v2"], entries
    assert len(errors) == 1 and "not an entry" in errors[0], f"a malformed line is an error: {errors}"
    workflow = (
        "jobs:\n"
        "  build:\n"
        "    uses: ./.github/workflows/apple.yml\n"
        "  test:\n"
        "    steps:\n"
        "      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1\n"
        "      - name: Restore\n"
        "        uses: 'actions/cache/restore@55cc8345863c7cc4c66a329aec7e433d2d1c52a9'\n"
        '      - uses: "actions/cache@55cc8345863c7cc4c66a329aec7e433d2d1c52a9"\n'
        "      - uses: monalisa/octocat/sub@abc\n"
        "      - uses: pinned/action@v3\n"
        "      - run: echo 'uses: not/an-action@v1'\n"
    )
    found = blocked([("ci.yml", workflow)], entries)
    assert found == [
        ("ci.yml", "actions/cache@55cc8345863c7cc4c66a329aec7e433d2d1c52a9"),
        ("ci.yml", "pinned/action@v3"),
    ], f"local and listed uses pass; a path's entry doesn't cover its parent, nor a ref another: {found}"
    assert not is_allowed("actions/cache/restore@abc", ["actions/cache@*"]), "a parent doesn't cover a path"
    print("ok: the allow list check passes listed actions and names the others")


def main(argv):
    if argv == ["--self-check"]:
        self_check()
        return 0
    if argv:
        print(__doc__, file=sys.stderr)
        return 2
    entries, errors = read_entries(LIST.read_text(encoding="utf-8"))
    for error in errors:
        print(f"error: {LIST.relative_to(ROOT)} {error}", file=sys.stderr)
    found = blocked(workflow_files(), entries)
    for name, action in found:
        print(
            f"error: {name} uses {action}, which the organisation's Actions allow list doesn't hold, so "
            "GitHub won't start the workflow. Add it to the organisation's list first, then to "
            ".github/allowed-actions.txt",
            file=sys.stderr,
        )
    if errors or found:
        return 1
    print(f"ok: every action the workflows use is in the allow list ({len(entries)} entries)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
