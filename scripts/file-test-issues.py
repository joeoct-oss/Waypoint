#!/usr/bin/env python3
#
#  file-test-issues.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.

"""Files the flaky tests CI found as issues of this repository.

`--flaky <folder>` reads the verdicts scripts/flaky-tests.py wrote (`*-flaky.json`, in any folder
below) for one workflow run. Each UI test that passed only on its retry gets one open issue,
`Flaky UI test: <Class>/<test>`, with the flaky-test label and a table with one row for each run
it flaked in (TESTING.md, "Flaky tests and quarantine"):

- A test with an open issue gets a new row in it. A run already in the table adds nothing, so
  reading the same run again changes nothing.
- The second flake within 7 days also posts a comment that asks for the quarantine.
- GitHub has no way to change an issue only if nobody else just did, so a row a person saves
  between this script's read and its write a moment later is lost. The issue's edit history
  keeps it.
- A test the checkout doesn't hold is passed over. The checkout is main, so a pull request's new
  test is its author's to fix, not an issue here.
- The verdicts may come from a pull request's run, so nothing in them is trusted: a test's name
  must be a plain name, and the failure line is cut and shown as code.

It reads REPOSITORY (owner/repo), RUN_URL, RUN_DATE (YYYY-MM-DD) and RUN_COMMIT, and calls the
GitHub CLI, which reads GH_TOKEN. The nightly run's issue is scripts/report-scheduled-run.py's.

Usage: scripts/file-test-issues.py --flaky <folder>
       scripts/file-test-issues.py --self-check
"""

import argparse
import contextlib
import datetime
import io
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from collections.abc import Iterator
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Protocol

UI_TESTS = Path(__file__).resolve().parent.parent / "Example" / "WaypointExampleUITests"
TEST_NAME = re.compile(r"WaypointExampleUITests/([A-Za-z_][A-Za-z0-9_]*)/(test[A-Za-z0-9_]*)")
ROW_DATE = re.compile(r"^\| (\d{4}-\d{2}-\d{2})\b", re.MULTILINE)
FLAKY_LABEL = "flaky-test"
QUARANTINE_DAYS = 7
FAILURE_LIMIT = 200
GH = shutil.which("gh") or "gh"

# A JSON object as json.load reads it.
type JSONObject = dict[str, Any]


@dataclass(frozen=True)
class Run:
    """The workflow run the results come from."""

    url: str
    date: str
    commit: str


class Issues(Protocol):
    """What filing needs from GitHub: the real one, or the self-check's stand-in."""

    def open_issue(self, title: str, label: str) -> JSONObject | None:
        """The open issue with this exact title, or None."""

    def create(self, title: str, label: str, body: str) -> None:
        """Opens an issue."""

    def edit(self, number: int, fields: dict[str, str]) -> None:
        """Changes an issue's fields."""

    def comment(self, number: int, body: str) -> None:
        """Posts a comment on an issue."""


class GitHub:
    """The repository's issues, through the GitHub CLI."""

    def __init__(self, repository: str) -> None:
        """Takes the repository as owner/repo."""
        self.path = f"repos/{repository}/issues"

    def call(self, *arguments: str, fields: JSONObject | None = None) -> str:
        """Runs `gh api` and returns what it printed; the fields go in as JSON."""
        command = [GH, "api", *arguments]
        if fields is not None:
            command += ["--input", "-"]
        result = subprocess.run(
            command,
            input=json.dumps(fields) if fields is not None else None,
            capture_output=True,
            text=True,
            check=False,
        )
        if result.returncode != 0:
            raise RuntimeError(f"gh api {arguments[0]} failed: {result.stderr.strip()}")
        return result.stdout

    def open_issue(self, title: str, label: str) -> JSONObject | None:
        """The open issue with this exact title, or None."""
        lines = self.call(f"{self.path}?state=open&labels={label}&per_page=100", "--paginate", "--jq", ".[] | @json")
        issues = (json.loads(line) for line in lines.splitlines())
        return next((issue for issue in issues if issue["title"] == title and "pull_request" not in issue), None)

    def create(self, title: str, label: str, body: str) -> None:
        """Opens an issue."""
        self.call(self.path, fields={"title": title, "labels": [label], "body": body})

    def edit(self, number: int, fields: dict[str, str]) -> None:
        """Changes an issue's fields."""
        self.call(f"{self.path}/{number}", "--method", "PATCH", fields=fields)

    def comment(self, number: int, body: str) -> None:
        """Posts a comment on an issue."""
        self.call(f"{self.path}/{number}/comments", fields={"body": body})


def as_code(text: str) -> str:
    """The text on one line, cut, and shown as code, so nothing in it links, mentions or formats."""
    line = " ".join(text.split()).replace("`", "'").replace("|", "/")
    if len(line) > FAILURE_LIMIT:
        line = line[:FAILURE_LIMIT] + "..."
    return f"`{line}`" if line else "not recorded"


def flakes(folder: Path) -> dict[str, str]:
    """Each flaky test in the verdicts below the folder, with its first failure line."""
    found: dict[str, str] = {}
    for path in sorted(folder.rglob("*-flaky.json")):
        try:
            records = json.loads(path.read_text(encoding="utf-8"))
        except ValueError as error:
            print(f"::warning::{path.name} isn't JSON, so it was passed over ({error}).")
            continue
        for record in records if isinstance(records, list) else []:
            if not isinstance(record, dict) or record.get("kind") != "flaky":
                continue
            name = TEST_NAME.fullmatch(str(record.get("test")))
            if name:
                found.setdefault(f"{name[1]}/{name[2]}", str(record.get("failure") or ""))
    return found


def is_on_main(test: str, folder: Path) -> bool:
    """Says whether the checkout's UI tests hold the test, given as <Class>/<test>."""
    suite, method = test.split("/")
    declares = re.compile(rf"\bclass\s+{suite}\b")
    has = re.compile(rf"\bfunc\s+{method}\s*\(")
    sources = (path.read_text(encoding="utf-8") for path in folder.rglob("*.swift"))
    return any(declares.search(source) and has.search(source) for source in sources)


def with_row(body: str, row: str) -> str:
    """The issue's text with the row after the last row of its table, or in a new table."""
    lines = body.replace("\r\n", "\n").rstrip().split("\n")
    rows = [index for index, line in enumerate(lines) if line.startswith("| ")]
    if not rows:
        return "\n".join([*lines, "", *table_head(), row]) + "\n"
    return "\n".join([*lines[: rows[-1] + 1], row, *lines[rows[-1] + 1 :]]) + "\n"


def table_head() -> list[str]:
    """The first two lines of the table of flakes."""
    return ["| Date | Commit | Run | First failure line |", "| --- | --- | --- | --- |"]


def second_in_a_week(body: str, date: str) -> bool:
    """Says whether the table holds another flake within 7 days of the date, before or after it.

    Runs are filed as they end, so an older run can come after a newer one.
    """
    today = datetime.date.fromisoformat(date)
    days = [(today - datetime.date.fromisoformat(found)).days for found in ROW_DATE.findall(body)]
    return any(abs(count) < QUARANTINE_DAYS for count in days)


def file_flakes(found: dict[str, str], run: Run, issues: Issues, tests: Path) -> None:
    """Opens or updates the issue of each flaky test that main holds."""
    for test, failure in found.items():
        if not is_on_main(test, tests):
            print(f"{test} isn't on main, so it gets no issue.")
            continue
        title = f"Flaky UI test: {test}"
        row = f"| {run.date} | `{run.commit[:7]}` | [CI run]({run.url}) | {as_code(failure)} |"
        issue = issues.open_issue(title, FLAKY_LABEL)
        if issue is None:
            intro = (
                "This UI test failed on its first try and passed on its retry, so it blocked nothing. "
                'What happens next is in TESTING.md, under "Flaky tests and quarantine".'
            )
            issues.create(title, FLAKY_LABEL, "\n".join([intro, "", *table_head(), row]) + "\n")
            print(f"Opened: {title}")
            continue
        body = issue.get("body") or ""
        if f"({run.url})" in body:
            print(f"{title} already lists this run.")
            continue
        # Before the row: a row marks the run as filed, so a comment that failed after it would
        # never be made. The other way round, a retry can only repeat the comment.
        if second_in_a_week(body, run.date):
            issues.comment(
                issue["number"],
                f"This test flaked again within {QUARANTINE_DAYS} days, so TESTING.md asks for its quarantine: "
                "a pull request that adds it to `Example/quarantine.json`.",
            )
        issues.edit(issue["number"], {"body": with_row(body, row)})
        print(f"Updated: {title}")


class StandIn:
    """The self-check's issues, kept in memory."""

    def __init__(self) -> None:
        """Starts with no issue."""
        self.issues: list[JSONObject] = []
        self.comments: list[str] = []
        self.refuses_comments = False

    def open_issue(self, title: str, label: str) -> JSONObject | None:
        """The open issue with this exact title, or None."""
        matches = (issue for issue in self.issues if issue["title"] == title and issue["label"] == label)
        return next((issue for issue in matches if issue["state"] == "open"), None)

    def create(self, title: str, label: str, body: str) -> None:
        """Opens an issue."""
        number = len(self.issues) + 1
        self.issues.append({"number": number, "title": title, "label": label, "body": body, "state": "open"})

    def edit(self, number: int, fields: dict[str, str]) -> None:
        """Changes an issue's fields."""
        self.issues[number - 1].update(fields)

    def comment(self, number: int, body: str) -> None:
        """Posts a comment on an issue."""
        if self.refuses_comments:
            raise RuntimeError("busy")
        self.comments.append(f"{number}: {body}")


def flaky_cases(work: Path) -> Iterator[tuple[bool, str]]:
    """The self-check's cases for flaky tests, as (passed, promise)."""
    tests = work / "tests"
    tests.mkdir()
    (tests / "Shop.swift").write_text(
        "final class ShopTests: XCTestCase {\n    func testOpens() {}\n}\n", encoding="utf-8"
    )
    verdicts = work / "verdicts" / "flaky-verdict-ui-1"
    verdicts.mkdir(parents=True)
    records = [
        {"test": "WaypointExampleUITests/ShopTests/testOpens", "kind": "flaky", "failure": "@someone `x` | a\nb"},
        {"test": "WaypointExampleUITests/ShopTests/testNew", "kind": "flaky", "failure": ""},
        {"test": "WaypointExampleUITests/ShopTests/testBroken", "kind": "failed", "failure": ""},
        {"test": "WaypointExampleUITests/ShopTests/testOpens](http://x)", "kind": "flaky", "failure": ""},
        "not a record",
    ]
    (verdicts / "ui-shard-1-flaky.json").write_text(json.dumps(records), encoding="utf-8")
    (verdicts / "broken-flaky.json").write_text("{", encoding="utf-8")
    found = flakes(work / "verdicts")
    yield list(found) == ["ShopTests/testOpens", "ShopTests/testNew"], "only flaky tests with a plain name are read"

    issues = StandIn()
    first = Run("https://example.com/1", "2026-12-24", "a" * 40)
    file_flakes(found, first, issues, tests)
    yield [issue["title"] for issue in issues.issues] == ["Flaky UI test: ShopTests/testOpens"], "only a test on main"
    yield "| `@someone 'x' / a b` |" in issues.issues[0]["body"], "a failure line is shown as code, on one line"
    file_flakes(found, first, issues, tests)
    yield issues.issues[0]["body"].count("example.com/1") == 1, "the same run is listed once"
    yield not issues.comments, "one flake asks for no quarantine"
    file_flakes(found, Run("https://example.com/2", "2026-12-30", "b" * 40), issues, tests)
    yield len(issues.issues) == 1 and issues.issues[0]["body"].count("\n| 2026-") == 2, "a second flake adds a row"
    yield len(issues.comments) == 1, "a second flake on the 7th day asks for the quarantine"
    file_flakes(found, Run("https://example.com/3", "2027-01-06", "c" * 40), issues, tests)
    yield len(issues.comments) == 1, "a flake 7 days after the last one doesn't"
    late = StandIn()
    file_flakes(found, Run("https://example.com/2", "2026-12-25", "b" * 40), late, tests)
    late.refuses_comments = True
    with contextlib.suppress(RuntimeError):
        file_flakes(found, first, late, tests)
    late.refuses_comments = False
    file_flakes(found, first, late, tests)
    yield len(late.comments) == 1, "an older run filed later asks too, also after the comment failed once"
    yield late.issues[0]["body"].count("example.com/1") == 1, "and is listed once"
    issues.edit(1, {"state": "closed"})
    file_flakes(found, Run("https://example.com/4", "2027-01-07", "d" * 40), issues, tests)
    yield len(issues.issues) == 2, "a closed issue isn't used again"
    yield (
        with_row("Text\n\n| a |\n| - |\n\nEnd\n", "| b |") == "Text\n\n| a |\n| - |\n| b |\n\nEnd\n",
        "text under the table",
    )
    yield as_code("x" * (FAILURE_LIMIT + 1)).endswith("...`"), "a long failure line is cut"


def self_check() -> int:
    """Runs the script's own cases; returns the exit status."""
    with tempfile.TemporaryDirectory() as folder, contextlib.redirect_stdout(io.StringIO()):
        cases = list(flaky_cases(Path(folder)))
    failed = [promise for passed, promise in cases if not passed]
    for promise in failed:
        print(f"FAIL: {promise}", file=sys.stderr)
    print(f"{len(cases) - len(failed)} of {len(cases)} cases passed")
    return 1 if failed else 0


def main() -> int:
    """Runs the mode the arguments name; returns the exit status."""
    parser = argparse.ArgumentParser()
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--flaky", type=Path)
    mode.add_argument("--self-check", action="store_true")
    arguments = parser.parse_args()
    if arguments.self_check:
        return self_check()
    run = Run(os.environ["RUN_URL"], os.environ["RUN_DATE"][:10], os.environ["RUN_COMMIT"])
    file_flakes(flakes(arguments.flaky), run, GitHub(os.environ["REPOSITORY"]), UI_TESTS)
    return 0


if __name__ == "__main__":
    sys.exit(main())
