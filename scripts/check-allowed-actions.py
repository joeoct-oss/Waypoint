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

Every `uses:` key in .github/workflows and .github/actions is checked, except a local `./` one
and text inside a block scalar such as a `run: |` script. The organisation's own actions and
reusable workflows (`joeoct-oss/...`) are allowed without an entry, as GitHub allows them.
The script reads lines, not YAML, so it needs only the standard library: a `uses` key must be a
block key (`uses: owner/repo@sha`, the key quoted or not), and one inside a flow mapping
(`{uses: ...}`) is an error that asks for that form. `uses` is never a variable name in an
`env:` map, since it would read as an action.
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
# A step's or a job's `uses:`, the key and the value quoted or not, with any comment after it.
USES = re.compile(r"""^\s*(?:-\s+)?["']?uses["']?:\s*["']?([^"'\s#]+)""", re.MULTILINE)
# A key whose value is a block scalar (`run: |`, `script: >-`): the lines under it are text.
BLOCK = re.compile(r"^(\s*(?:-\s+)?)[\w.-]+:\s*[|>][-+0-9]*\s*(?:#.*)?$")
# A `uses` key inside a flow mapping (`{... uses: ...}`), which the line pattern can't read.
FLOW_USES = re.compile(r"""\{[^}\n]*["']?\buses["']?\s*:""")
# The organisation's own actions, which its setting allows without a list entry.
OWNER = "joeoct-oss"
# `owner/*`, or `owner/repo@ref` with an optional path after the repo; the ref may be `*`.
ENTRY = re.compile(r"^[\w.-]+/(?:\*|[\w.-]+(?:/[\w.*/-]+)?@\S+)$")


def read_entries(text: str) -> tuple[list[str], list[str]]:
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


def without_block_text(text: str) -> str:
    """The workflow's lines with the text of every block scalar left out."""
    kept, block_indent = [], None
    for line in text.splitlines():
        indent = len(line) - len(line.lstrip())
        if block_indent is not None:
            if not line.strip() or indent > block_indent:
                continue
            block_indent = None
        kept.append(line)
        match = BLOCK.match(line)
        if match:
            block_indent = len(match.group(1))
    return "\n".join(kept)


def used_actions(text: str) -> list[str]:
    """Every action a workflow file uses, leaving out local ones and text in scripts."""
    uses = USES.findall(without_block_text(text))
    return [action for action in uses if not action.startswith("./")]


def flow_uses(text: str) -> int:
    """How many `uses` keys sit inside a flow mapping, outside script text."""
    return len(FLOW_USES.findall(without_block_text(text)))


def is_allowed(action: str, entries: list[str]) -> bool:
    """Whether one of the entries allows the action, as GitHub decides it."""
    if action.lower().startswith(OWNER + "/"):
        return True
    return any(fnmatch.fnmatchcase(action, entry) for entry in entries)


def blocked(files: list[tuple[str, str]], entries: list[str]) -> list[tuple[str, str]]:
    """(file, action) for each use that no entry allows."""
    return [
        (name, action)
        for name, text in files
        for action in used_actions(text)
        if not is_allowed(action, entries)
    ]


def workflow_files() -> list[tuple[str, str]]:
    """(path relative to the repo, text) for each workflow and action file."""
    paths = sorted(
        path
        for folder in FOLDERS
        if folder.is_dir()
        for path in folder.rglob("*")
        if path.suffix in (".yml", ".yaml")
    )
    return [(str(path.relative_to(ROOT)), path.read_text(encoding="utf-8")) for path in paths]


def self_check() -> None:
    """Checks the list reading and the matching on made-up workflows; an assert names a failure."""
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
        "      - run: |\n"
        "          cat <<'YAML'\n"
        "          uses: also/not-an-action@v1\n"
        "\n"
        "            - uses: still/text@v1\n"
        "          YAML\n"
        "      - uses: after/the-block@v1\n"
        "      - name: |\n"
        "          A long name\n"
        "        uses: beside/a-block-name@v1\n"
        "      - 'uses': quoted/key@v1\n"
        "  reuse:\n"
        "    uses: joeoct-oss/Waypoint/.github/workflows/ci.yml@25a659c7fef61939bfdd275723e7209d03cebc21\n"
    )
    found = blocked([("ci.yml", workflow)], entries)
    assert found == [
        ("ci.yml", "actions/cache@55cc8345863c7cc4c66a329aec7e433d2d1c52a9"),
        ("ci.yml", "pinned/action@v3"),
        ("ci.yml", "after/the-block@v1"),
        ("ci.yml", "beside/a-block-name@v1"),
        ("ci.yml", "quoted/key@v1"),
    ], (
        "local, listed and the organisation's own uses pass, script text isn't a use; "
        f"a path's entry doesn't cover its parent, nor a ref another: {found}"
    )
    assert flow_uses("      - {name: Flow, uses: flow/style@v1}\n") == 1, "a flow mapping is refused"
    assert flow_uses("      - run: |\n          echo '{uses: x}'\n") == 0, "script text isn't refused"
    assert not is_allowed("actions/cache/restore@abc", ["actions/cache@*"]), "a parent doesn't cover a path"
    print("ok: the allow list check passes listed actions and names the others")


def main(argv: list[str]) -> int:
    """Runs the check, or the self-check, and returns the exit code."""
    if argv == ["--self-check"]:
        self_check()
        return 0
    if argv:
        print(__doc__, file=sys.stderr)
        return 2
    entries, errors = read_entries(LIST.read_text(encoding="utf-8"))
    for error in errors:
        print(f"error: {LIST.relative_to(ROOT)} {error}", file=sys.stderr)
    files = workflow_files()
    unread = [name for name, text in files if flow_uses(text)]
    for name in unread:
        print(
            f"error: {name} has a uses key inside {{...}}; write the step as block YAML, "
            "with uses: on its own line, so this check can read it",
            file=sys.stderr,
        )
    found = blocked(files, entries)
    for name, action in found:
        print(
            f"error: {name} uses {action}, which the organisation's Actions allow list doesn't hold, so "
            "GitHub won't start the workflow. Add it to the organisation's list first, then to "
            ".github/allowed-actions.txt",
            file=sys.stderr,
        )
    if errors or unread or found:
        return 1
    print(f"ok: every action the workflows use is in the allow list ({len(entries)} entries)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
