#!/usr/bin/env python3
#
#  flaky-tests.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.

"""Decides whether an example app test step passed.

It reads the JSON that `xcrun xcresulttool get test-results tests --path <bundle>` writes, from
standard input, and the quarantine list in Example/quarantine.json. The step ran with
`-retry-tests-on-failure -test-iterations 2`, so a failed test ran once more. See TESTING.md, "Flaky
tests and quarantine".

- A UI test that failed, then passed on its retry, is flaky: it doesn't block, and it is printed
  as `Flaky: <test>` with its first failure line.
- A UI test that failed every try blocks, unless it is in quarantine and its entry hasn't
  expired: then it is printed as `Quarantined: <test>` and doesn't block.
- A unit test that failed any try blocks: only UI tests may pass on a retry.
- A step that failed with no failed test (a build error, a runner that never started) blocks, and
  so does a failed step with a failure outside its tests (a runner that crashed between tests, a
  build error the bundle records, given as `--other-errors`), whatever its tests did.
- Without `--quarantine` nothing is quarantined: `test-mac.sh --only` passes none, so the one test
  it runs always counts.

Exit status: 0 when nothing blocks, 1 when something does, 2 when the quarantine file is wrong.

Usage:
  xcrun xcresulttool get test-results tests --path <bundle> |
      scripts/flaky-tests.py --step-status <n> [--other-errors <n>] [--quarantine <file>]
          [--today YYYY-MM-DD] [--out <json>]
  scripts/flaky-tests.py --check-quarantine <file> [--today YYYY-MM-DD]
  scripts/flaky-tests.py --list-quarantine <file> [--today YYYY-MM-DD]
  xcrun xcresulttool get test-results tests --path <bundle> |
      scripts/flaky-tests.py --stress <test> --repeats <n> --step-status <n>
          --results-dir <folder> [--out <json>]
  scripts/flaky-tests.py --summary <results folder>
  xcrun xcresulttool get test-results tests --path <bundle> |
      scripts/flaky-tests.py --any-test-ran

A stress run (`--stress`) judges one quarantined test that ran `--repeats` times in a row with
no retry: it passed the stress run when it passed every one of those tries and didn't fail in
the run's earlier steps, whose verdicts are in `--results-dir`. It prints `Stress passed: <test>`
or `Stress failed: <test>` with why, and always exits 0: a stress run gates nothing.

`--any-test-ran` exits 0 when a test passed or failed, and 1 when results that can be read hold
none, so the test runner never got as far as a test. Results that can't be read exit 0 too: nothing
shows that the runner stalled.
"""

import argparse
import datetime
import json
import re
import sys
from collections.abc import Iterable, Iterator
from pathlib import Path
from typing import Any

# A JSON object as json.load reads it.
JSONObject = dict[str, Any]

MAX_QUARANTINED = 3
QUARANTINE_DAYS = 7
# The suite Xcode puts a runner that crashed or never started in, as if it were a test.
RUNNER_FAILURES = "System Failures"
UI_BUNDLE = "WaypointExampleUITests"
TEST_NAME = re.compile(r"^WaypointExampleUITests/[A-Za-z_][A-Za-z0-9_]*/[A-Za-z_][A-Za-z0-9_]*$")


class QuarantineError(Exception):
    """The quarantine file breaks its rules; the message says how."""


def read_quarantine(path: str | None, today: datetime.date) -> tuple[dict[str, JSONObject], dict[str, JSONObject]]:
    """The quarantine's entries as (active, expired) dictionaries keyed by test name.

    Raises:
        QuarantineError: with every reason the file breaks the rules.
    """
    if not path or not Path(path).exists():
        return {}, {}
    try:
        with Path(path).open(encoding="utf-8") as handle:
            data = json.load(handle)
    except ValueError as error:
        raise QuarantineError(f"{path} isn't valid JSON ({error})") from error
    tests = data.get("tests") if isinstance(data, dict) else None
    if not isinstance(tests, list):
        raise QuarantineError(f'{path} needs a "tests" list')
    problems: list[str] = []
    if len(tests) > MAX_QUARANTINED:
        problems.append(f"{len(tests)} tests are quarantined; at most {MAX_QUARANTINED} may be")
    active: dict[str, JSONObject] = {}
    expired: dict[str, JSONObject] = {}
    for index, entry in enumerate(tests, start=1):
        record = read_entry(index, entry, today, active.keys() | expired.keys(), problems)
        if record is None:
            continue
        if (today - datetime.date.fromisoformat(record["since"])).days < QUARANTINE_DAYS:
            active[record["test"]] = record
        else:
            expired[record["test"]] = record
    if problems:
        raise QuarantineError("; ".join(problems))
    return active, expired


def read_entry(
    index: int, entry: object, today: datetime.date, listed: Iterable[str], problems: list[str]
) -> JSONObject | None:
    """One quarantine entry as a record, or None when it can't be one.

    Adds every rule it breaks to `problems`; `listed` holds the tests read before it.
    """
    if not isinstance(entry, dict):
        problems.append(f"entry {index} isn't an object")
        return None
    name = entry.get("test")
    label = name if isinstance(name, str) else f"entry {index}"
    if not isinstance(name, str) or not TEST_NAME.match(name):
        problems.append(f"{label}: the test must read {UI_BUNDLE}/<Class>/<test>")
    elif name in listed:
        problems.append(f"{label}: listed twice")
    issue = entry.get("issue")
    if not isinstance(issue, int) or isinstance(issue, bool) or issue < 1:
        problems.append(f"{label}: needs the number of its open flaky-test issue")
    try:
        since = datetime.date.fromisoformat(str(entry.get("since")))
    except ValueError:
        problems.append(f"{label}: since must be a date like 2026-11-26")
        return None
    if since > today:
        problems.append(f"{label}: since {since} is in the future")
        return None
    if not isinstance(name, str):
        return None
    return {
        "test": name,
        "issue": issue,
        "since": since.isoformat(),
        "until": (since + datetime.timedelta(days=QUARANTINE_DAYS - 1)).isoformat(),
    }


def descendants(node: JSONObject) -> Iterator[JSONObject]:
    """Every node under `node`, depth first."""
    for child in node.get("children", []) or []:
        yield child
        yield from descendants(child)


def first_failure(node: JSONObject) -> str:
    """The first failure message under `node`, or "" when there is none."""
    for child in descendants(node):
        if child.get("nodeType") == "Failure Message":
            return child.get("name", "").strip()
    return ""


def test_case(
    node: JSONObject, bundle: JSONObject | None, suite: str | None
) -> tuple[str, bool, list[str | None], str]:
    """One test case node as (name, is_ui, tries, first failure line), tries oldest first."""
    bundle_name = (bundle or {}).get("name", "")
    is_ui = (bundle or {}).get("nodeType") == "UI test bundle" or bundle_name.endswith("UITests")
    # A Swift Testing test with a display name shows that name in `name`, so the test's
    # identifier (`<Suite>/<function>()`) names it when the bundle has one.
    identifier = node.get("nodeIdentifier") or ""
    if identifier.count("/") == 1:
        name = f"{bundle_name}/{identifier}" if bundle_name else identifier
    else:
        test = node.get("name", "?")
        name = "/".join(part for part in (bundle_name, suite, test) if part)
    name = name.removesuffix("()")
    tries = [child.get("result") for child in descendants(node) if child.get("nodeType") == "Repetition"]
    if not tries:
        tries = [node.get("result")]
    return name, is_ui, tries, first_failure(node)


def test_cases(
    nodes: Iterable[JSONObject], bundle: JSONObject | None = None, suite: str | None = None
) -> Iterator[tuple[str, bool, list[str | None], str]]:
    """Every test case as (name, is_ui, tries, first failure line), tries oldest first."""
    for node in nodes:
        kind = node.get("nodeType")
        if kind in ("Unit test bundle", "UI test bundle"):
            yield from test_cases(node.get("children", []), node, None)
        elif kind == "Test Suite":
            yield from test_cases(node.get("children", []), bundle, node.get("name"))
        elif kind == "Test Case":
            yield test_case(node, bundle, suite)
        else:
            yield from test_cases(node.get("children", []), bundle, suite)


def loose_failures(nodes: Iterable[JSONObject]) -> Iterator[str]:
    """Failure messages outside every test case, such as a runner that crashed between tests."""
    for node in nodes:
        if node.get("nodeType") == "Test Case":
            continue
        if node.get("nodeType") == "Failure Message":
            yield node.get("name", "").strip()
        else:
            yield from loose_failures(node.get("children", []) or [])


def judge_case(
    case: tuple[str, bool, list[str | None], str],
    active: dict[str, JSONObject],
    expired: dict[str, JSONObject],
) -> tuple[str | None, JSONObject]:
    """One failed test case's verdict: (its blocking line, or None, and its record)."""
    name, is_ui, tries, failure = case
    failures = sum(1 for result in tries if result == "Failed")
    passed = any(result == "Passed" for result in tries)
    detail = f" ({failure})" if failure else ""
    record: JSONObject = {"test": name, "kind": "failed", "tries": len(tries), "failures": failures, "failure": failure}
    if passed and is_ui:
        print(f"Flaky: {name} failed {failures} of {len(tries)} tries, then passed{detail}")
        return None, {**record, "kind": "flaky"}
    if passed:
        return f"{name} passed only on a retry, which only a UI test may{detail}", record
    if is_ui and name in active:
        entry = active[name]
        print(
            f"Quarantined: {name} failed every try; it doesn't block until {entry['until']}, "
            f"issue #{entry['issue']}{detail}"
        )
        return None, {**record, "kind": "quarantined", "issue": entry["issue"]}
    if name in expired:
        print(f"Quarantine expired: {name} was quarantined until {expired[name]['until']}, so it blocks again")
    return f"{name} failed every try ({len(tries)}){detail}", record


def step_failures(data: JSONObject, step_status: int, other_errors: int, failed_any: bool) -> list[str]:
    """The blocking lines for a failed step's failures outside its tests."""
    if step_status == 0:
        return []
    blocking = [f"the step failed outside its tests: {line}" for line in loose_failures(data.get("testNodes", []))]
    if other_errors > 0:
        blocking.append(f"the step failed with {other_errors} error(s) outside its tests (the bundle's build results)")
    if not failed_any:
        blocking.append(
            f"the step failed (status {step_status}) and no test failed: it isn't a test result, so it fails as it is"
        )
    return blocking


def judge(
    data: JSONObject,
    step_status: int,
    active: dict[str, JSONObject],
    expired: dict[str, JSONObject],
    other_errors: int = 0,
) -> tuple[list[str], list[JSONObject]]:
    """The step's verdict: (blocking lines, records for the report).

    A failed step passes only when its failed tests account for every failure: a failure outside
    the tests (`loose_failures`, or `other_errors` from the bundle's build results) keeps it failed.
    """
    blocking: list[str] = []
    records: list[JSONObject] = []
    for case in test_cases(data.get("testNodes", [])):
        if "Failed" not in case[2]:
            continue
        line, record = judge_case(case, active, expired)
        if line:
            blocking.append(line)
        records.append(record)
    blocking.extend(step_failures(data, step_status, other_errors, failed_any=bool(records)))
    return blocking, records


def result_files(folder: str) -> list[Path]:
    """The files in `folder`, by name, or none when it isn't a folder."""
    directory = Path(folder)
    return sorted(directory.iterdir()) if directory.is_dir() else []


def earlier_failures(folder: str, test: str) -> list[str]:
    """The steps in `folder` whose verdict lists `test` as flaky or quarantined."""
    steps = []
    for path in result_files(folder):
        if path.name.endswith("-flaky.json"):
            with path.open(encoding="utf-8") as handle:
                if any(record.get("test") == test for record in json.load(handle)):
                    steps.append(path.name[: -len("-flaky.json")])
    return steps


def stress(data: JSONObject, test: str, repeats: int, step_status: int, folder: str) -> JSONObject:
    """A stress record for `test`: passed only when every try passed, here and earlier."""
    tries: list[str | None] = []
    failure = ""
    for name, _, case_tries, case_failure in test_cases(data.get("testNodes", [])):
        if name == test:
            tries += case_tries
            failure = failure or case_failure
    passes = sum(1 for result in tries if result == "Passed")
    earlier = earlier_failures(folder, test)
    if earlier:
        why = f"it failed in {', '.join(earlier)}"
    elif not tries:
        why = "it didn't run"
    elif passes < len(tries):
        why = f"it failed {len(tries) - passes} of {len(tries)} tries" + (f" ({failure})" if failure else "")
    elif passes < repeats:
        why = f"it ran {passes} of {repeats} times"
    elif step_status != 0:
        why = f"its step failed (status {step_status})"
    else:
        why = ""
    if why:
        print(f"Stress failed: {test}: {why}")
    else:
        print(f"Stress passed: {test} passed {passes} of {passes} tries and the full run's")
    return {"test": test, "kind": "stress", "passed": not why, "why": why, "tries": len(tries)}


def record_line(record: JSONObject, step: str) -> str:
    """One line of the summary for a flaky, quarantined, failed or stress record."""
    if record["kind"] == "stress":
        result = "Stress passed" if record["passed"] else "Stress failed"
        why = f": {record['why']}" if record.get("why") else ""
        return f"  {result}: {record['test']}{why}"
    kind = {"flaky": "Flaky", "quarantined": "Quarantined"}.get(record["kind"], "Failed")
    failure = f": {record['failure']}" if record.get("failure") else ""
    return f"  {kind}: {record['test']} ({step}){failure}"


def summary(folder: str) -> None:
    """Prints every flaky, quarantined, failed and stress record in the results folder."""
    lines = []
    for suffix in ("-flaky.json", "-stress.json"):
        for path in (path for path in result_files(folder) if path.name.endswith(suffix)):
            with path.open(encoding="utf-8") as handle:
                records = json.load(handle)
            step = path.name[: -len(suffix)]
            lines += [record_line(record, step) for record in (records if isinstance(records, list) else [records])]
    print("Flaky tests:")
    print("\n".join(lines) if lines else "  none")


def read_results() -> tuple[JSONObject | None, object]:
    """The test results JSON on standard input.

    Returns:
        (data, None), or (None, why) when it can't be read.
    """
    try:
        data = json.load(sys.stdin)
    except ValueError as error:
        return None, error
    if not isinstance(data, dict):
        return None, "not an object"
    return data, None


def write_json(path: str | None, value: object) -> None:
    """Writes `value` as JSON to `path`, when a path is given."""
    if path:
        with Path(path).open("w", encoding="utf-8") as handle:
            json.dump(value, handle, indent=2)


def list_quarantine(args: argparse.Namespace, today: datetime.date) -> int:
    """Prints the tests in quarantine today; returns the exit status."""
    try:
        active, _ = read_quarantine(args.list_quarantine, today)
    except QuarantineError as error:
        print(f"error: the quarantine file is wrong: {error}", file=sys.stderr)
        return 2
    for name in active:
        print(name)
    return 0


def any_test_ran() -> int:
    """Whether the results on standard input hold a test that ran; returns the exit status."""
    data, _ = read_results()
    if data is None:
        return 0
    for name, _, tries, _ in test_cases(data.get("testNodes", [])):
        if f"/{RUNNER_FAILURES}/" not in name and {"Passed", "Failed"} & set(tries):
            return 0
    return 1


def stress_run(args: argparse.Namespace) -> int:
    """Judges a stress run and writes its record; returns the exit status, always 0."""
    data, _ = read_results()
    record = stress(data or {}, args.stress, args.repeats, args.step_status or 0, args.results_dir)
    write_json(args.out, record)
    return 0


def check_quarantine(args: argparse.Namespace, today: datetime.date) -> int:
    """Checks the quarantine file and warns about expired entries; returns the exit status."""
    try:
        active, expired = read_quarantine(args.check_quarantine, today)
    except QuarantineError as error:
        print(f"error: {error}", file=sys.stderr)
        return 2
    for name, entry in expired.items():
        print(f"warning: {name} was quarantined until {entry['until']}; remove it (issue #{entry['issue']})")
    print(f"ok: {len(active)} quarantined test(s), {len(expired)} expired")
    return 0


def judge_step(args: argparse.Namespace, today: datetime.date) -> int:
    """Judges a test step from its results on standard input; returns the exit status."""
    try:
        active, expired = read_quarantine(args.quarantine, today)
    except QuarantineError as error:
        print(f"error: the quarantine file is wrong: {error}", file=sys.stderr)
        return 2
    data, error = read_results()
    if data is None:
        # No readable results: the step's own status stands.
        print(f"note: no test results to judge ({error}); the step's own status stands")
        return 0 if args.step_status == 0 else 1
    blocking, records = judge(data, args.step_status, active, expired, args.other_errors)
    write_json(args.out, records)
    for line in blocking:
        print(f"error: {line}", file=sys.stderr)
    return 1 if blocking else 0


def main() -> int:
    """Runs the mode the arguments name; returns the exit status."""
    parser = argparse.ArgumentParser(add_help=True)
    parser.add_argument("--step-status", type=int)
    parser.add_argument("--other-errors", type=int, default=0)
    parser.add_argument("--quarantine")
    parser.add_argument("--today")
    parser.add_argument("--out")
    parser.add_argument("--check-quarantine")
    parser.add_argument("--summary")
    parser.add_argument("--list-quarantine")
    parser.add_argument("--stress")
    parser.add_argument("--repeats", type=int, default=5)
    parser.add_argument("--results-dir", default=".")
    parser.add_argument("--any-test-ran", action="store_true")
    args = parser.parse_args()
    today = datetime.date.fromisoformat(args.today) if args.today else datetime.datetime.now().astimezone().date()
    if args.summary:
        summary(args.summary)
        return 0
    if args.any_test_ran:
        return any_test_ran()
    if args.list_quarantine:
        return list_quarantine(args, today)
    if args.stress:
        return stress_run(args)
    if args.check_quarantine:
        return check_quarantine(args, today)
    if args.step_status is None:
        parser.error("--step-status is required")
    return judge_step(args, today)


if __name__ == "__main__":
    sys.exit(main())
