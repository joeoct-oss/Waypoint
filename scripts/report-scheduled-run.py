#!/usr/bin/env python3
#
#  report-scheduled-run.py
#  engineering-standards
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Keeps one issue open while a scheduled run fails, since nobody watches a run at night.

It runs as the last job of the scheduled workflow and reads that run's other jobs:
- A job that failed or timed out, or was stopped after it started, opens the issue named by
  --title, or adds a comment to it when it is open already. The text names each such job with a
  link to it.
- When every job passed, an open issue gets a comment and is closed.
- A job GitHub never found a runner for proves nothing either way, so a run whose other jobs passed
  changes no issue. It still fails, and its summary names them. Neither does a run in which no job
  ran, such as one whose jobs were all skipped.
- A run changes no issue once a newer run of its workflow on its branch has ended and proved
  something, so starting an old run again can't close the issue of a newer failure or open one for
  a night that was fixed since. Any attempt of the newer run counts, since an earlier attempt may
  have changed the issue. A newer run that is still going, or only lacked runners, doesn't
  silence it.
- When this script couldn't reach GitHub, start its job again in the same run: the run's list
  still holds the other jobs' results.
- A job named with --gate only reports the others, so it is left out. Name the job this script
  runs in too: its pass says nothing about the run.

Only an issue the workflow's own token opened counts, so nobody else's issue with the same title
is commented on or closed.

This is written as a shared file: it names no repository, workflow or job of its own.

Usage: report-scheduled-run.py --title <issue title> [--gate <job name>]...
       report-scheduled-run.py --self-check   runs the script's own cases, and exits
Environment: GITHUB_REPOSITORY (owner/name), GITHUB_RUN_ID, GITHUB_SERVER_URL, and GITHUB_TOKEN
with actions: read and issues: write. GITHUB_STEP_SUMMARY is optional.
"""

import argparse
import json
import os
import pathlib
import sys
import urllib.parse
import urllib.request
from collections.abc import Callable
from dataclasses import dataclass
from typing import Any

PAGE_SIZE = 100
# The login of the issues a workflow's own token opens.
OPENED_BY = "github-actions[bot]"

type Json = dict[str, Any]
type Caller = Callable[[str, str, Json | None], Any]


class ReportError(Exception):
    """GitHub couldn't be read or written, or its answer isn't of the expected form."""


@dataclass(frozen=True)
class Outcome:
    """What the finished jobs say: which failed, which never got a runner, and if any passed."""

    failed: list[Json]
    without_runner: list[Json]
    any_passed: bool

    @property
    def proves_something(self) -> bool:
        """Says whether a job failed, or the jobs ran and every one passed."""
        return bool(self.failed) or (self.any_passed and not self.without_runner)


def call_api(method: str, path: str, body: Json | None) -> Any:  # noqa: ANN401 - any JSON value
    """Returns GitHub's JSON answer.

    Raises:
        ReportError: the call failed or its answer isn't JSON.
    """
    api = os.environ.get("GITHUB_API_URL", "https://api.github.com")
    if not api.startswith("https://"):
        raise ReportError(f"GITHUB_API_URL isn't HTTPS: {api}")
    request = urllib.request.Request(  # noqa: S310 - the scheme is checked above
        f"{api}{path}",
        method=method,
        data=None if body is None else json.dumps(body).encode(),
        headers={
            "Authorization": f"Bearer {os.environ.get('GITHUB_TOKEN', '')}",
            "Accept": "application/vnd.github+json",
        },
    )
    try:
        with urllib.request.urlopen(request, timeout=20) as response:  # noqa: S310 - checked above
            return json.load(response)
    except (OSError, ValueError) as error:
        raise ReportError(f"{method} {path}: {error}") from error


def read_pages(call: Caller, path: str, key: str | None) -> list[Json]:
    """Returns every item of a paged list, held under the key or, with no key, the answer itself.

    Raises:
        ReportError: a page couldn't be read, or isn't such a list.
    """
    items: list[Json] = []
    page = 1
    while True:
        answer = call("GET", f"{path}&per_page={PAGE_SIZE}&page={page}", None)
        if key is not None:
            answer = answer.get(key) if isinstance(answer, dict) else None
        if not isinstance(answer, list):
            raise ReportError(f"{path}: the answer holds no list")
        items += answer
        if len(answer) < PAGE_SIZE:
            return items
        page += 1


def read_outcome(jobs: list[Json], gates: frozenset[str]) -> Outcome:
    """Returns what the run's finished jobs say."""
    failed, without_runner = [], []
    any_passed = False
    for job in jobs:
        conclusion = job.get("conclusion")
        if job.get("name") in gates or conclusion in (None, "skipped", "neutral"):
            continue
        if conclusion == "success":
            any_passed = True
        elif conclusion == "cancelled" and not job.get("runner_id") and not job.get("steps"):
            without_runner.append(job)
        else:
            failed.append(job)
    return Outcome(failed, without_runner, any_passed)


def failure_text(failed: list[Json], run_url: str) -> str:
    """Returns the issue's or comment's text for a run whose jobs failed."""
    lines = [f"- [{job.get('name')}]({job.get('html_url')}): {job.get('conclusion')}" for job in failed]
    listed = "\n".join(lines)
    return (
        f"These jobs didn't pass in [the scheduled run]({run_url}):\n\n{listed}\n\n"
        "The next scheduled run that passes closes this issue."
    )


def open_issue(call: Caller, repo: str, title: str) -> int | None:
    """Returns the number of the open issue an earlier run made, or None."""
    query = urllib.parse.urlencode({"state": "open", "creator": OPENED_BY})
    for issue in read_pages(call, f"/repos/{repo}/issues?{query}", None):
        if issue.get("title") == title and "pull_request" not in issue:
            return int(issue["number"])
    return None


def update_issue(call: Caller, repo: str, title: str, outcome: Outcome, run_url: str) -> str:
    """Opens, comments on or closes the issue as the outcome asks; returns what was done."""
    if not outcome.proves_something:
        names = ", ".join(str(job.get("name")) for job in outcome.without_runner)
        reason = f"GitHub had no runner for {names}" if names else "no job ran"
        return f"No issue changed: {reason}, so this run proves nothing."
    number = open_issue(call, repo, title)
    comments = f"/repos/{repo}/issues/{number}/comments"
    if outcome.failed:
        text = failure_text(outcome.failed, run_url)
        if number is None:
            made = call("POST", f"/repos/{repo}/issues", {"title": title, "body": text})
            return f"Opened issue #{made['number']}."
        call("POST", comments, {"body": text})
        return f"Added this run to issue #{number}."
    if number is None:
        return "Every job passed."
    call("POST", comments, {"body": f"Every job passed in [the scheduled run]({run_url})."})
    call("PATCH", f"/repos/{repo}/issues/{number}", {"state": "closed", "state_reason": "completed"})
    return f"Every job passed, so issue #{number} is closed."


def read_run(call: Caller, repo: str, run_id: str, gates: frozenset[str]) -> Outcome:
    """Returns what the jobs of the run's latest attempt say, those kept from an earlier one too."""
    return read_outcome(read_pages(call, f"/repos/{repo}/actions/runs/{run_id}/jobs?filter=latest", "jobs"), gates)


def has_proved_something(call: Caller, repo: str, run_id: str, gates: frozenset[str]) -> bool:
    """Says whether any attempt of the run proved something."""
    attempts: dict[int, list[Json]] = {}
    for job in read_pages(call, f"/repos/{repo}/actions/runs/{run_id}/jobs?filter=all", "jobs"):
        attempts.setdefault(job.get("run_attempt", 1), []).append(job)
    return any(read_outcome(jobs, gates).proves_something for jobs in attempts.values())


def is_superseded(call: Caller, repo: str, run_id: str, gates: frozenset[str]) -> bool:
    """Says whether a newer run of the workflow on the branch has ended and proved something.

    Raises:
        ReportError: the runs couldn't be read, or the answer isn't of the expected form.
    """
    run = call("GET", f"/repos/{repo}/actions/runs/{run_id}", None)
    try:
        since = f">={run['created_at']}"
        query = urllib.parse.urlencode({"branch": run["head_branch"], "status": "completed", "created": since})
        ended = read_pages(call, f"/repos/{repo}/actions/workflows/{run['workflow_id']}/runs?{query}", "workflow_runs")
        newer = [str(other["id"]) for other in ended if other["run_number"] > run["run_number"]]
    except (KeyError, TypeError) as error:
        raise ReportError(f"the workflow's runs: {error!r}") from error
    return any(has_proved_something(call, repo, other, gates) for other in newer)


def report(title: str, gates: frozenset[str]) -> int:
    """Reads this run and updates the issue; returns the exit status."""
    try:
        repo, run_id = os.environ["GITHUB_REPOSITORY"], os.environ["GITHUB_RUN_ID"]
        run_url = f"{os.environ['GITHUB_SERVER_URL']}/{repo}/actions/runs/{run_id}"
        outcome = read_run(call_api, repo, run_id, gates)
        if is_superseded(call_api, repo, run_id, gates):
            done = "No issue changed: a newer run of this workflow speaks for the branch."
        else:
            done = update_issue(call_api, repo, title, outcome, run_url)
    except (KeyError, ReportError) as error:
        print(f"::error::The scheduled run couldn't be reported: {error}", file=sys.stderr)
        return 1
    print(done)
    if summary := os.environ.get("GITHUB_STEP_SUMMARY"):
        with pathlib.Path(summary).open("a", encoding="utf-8") as output:
            output.write(f"{done}\n")
    return 0


# The self-check's stand-ins.
TITLE = "Nightly checks fail"
OWN_ISSUE = {"number": 5, "title": TITLE}
PASSED = {"name": "Tests", "conclusion": "success", "runner_id": 1, "steps": [{}]}
FAILED = {"name": "Mac", "conclusion": "failure", "runner_id": 1, "steps": [{}], "html_url": "https://x/1"}
TIMED_OUT = {"name": "Mac", "conclusion": "timed_out", "runner_id": 1, "steps": [{}], "html_url": "https://x/1"}
STOPPED = {"name": "Mac", "conclusion": "cancelled", "runner_id": 1, "steps": [{}], "html_url": "https://x/1"}
NO_RUNNER = {"name": "Phone", "conclusion": "cancelled", "runner_id": 0, "steps": []}
SKIPPED = {"name": "Mac", "conclusion": "skipped", "runner_id": 0, "steps": []}
GATE = {"name": "Gate", "conclusion": "failure", "runner_id": 1, "steps": [{}]}
REPORTING = {"name": "Report", "conclusion": None, "runner_id": 1, "steps": [{}]}
REPORTED = REPORTING | {"conclusion": "success"}
GATES = frozenset({"Gate", "Report"})

OPENS = ["POST /repos/owner/name/issues"]
COMMENTS = ["POST /repos/owner/name/issues/5/comments"]
CLOSES = [*COMMENTS, "PATCH /repos/owner/name/issues/5"]


def writes_for(jobs: list[Json], issues: list[Json]) -> list[str]:
    """Returns the writes the jobs lead to, as "METHOD path", when the issues are open."""
    writes: list[str] = []

    def call(method: str, path: str, _body: Json | None) -> Any:  # noqa: ANN401 - any JSON value
        if method == "GET":
            return issues
        writes.append(f"{method} {path}")
        return {"number": 9}

    update_issue(call, "owner/name", TITLE, read_outcome(jobs, GATES), "https://x")
    return writes


def superseded_by(ended: dict[int, list[Json]]) -> bool:
    """Returns what is_superseded says of run 4 when runs with these numbers and jobs ended."""

    def call(_method: str, path: str, _body: Json | None) -> Any:  # noqa: ANN401 - any JSON value
        if "/jobs?" in path:
            if "filter=all" not in path:
                raise ReportError(f"{path} leaves out the earlier attempts")
            return {"jobs": ended[int(path.split("/runs/")[1].split("/", maxsplit=1)[0])]}
        if path.endswith("/runs/4"):
            return {"workflow_id": 3, "head_branch": "main", "run_number": 4, "created_at": "2026-12-04T02:30:00Z"}
        if "status=completed" not in path or "branch=main" not in path or "created=%3E%3D2026-12-04" not in path:
            raise ReportError(f"{path} also lists runs that are still going, older ones or another branch's")
        start = (int(path.rsplit("&page=", maxsplit=1)[1]) - 1) * PAGE_SIZE
        newest_first = sorted(ended, reverse=True)[start : start + PAGE_SIZE]
        return {"workflow_runs": [{"id": number, "run_number": number} for number in newest_first]}

    return is_superseded(call, "owner/name", "4", GATES)


def self_check() -> int:
    """Runs the script's own cases; returns the exit status."""
    other_title = {"number": 5, "title": "Another"}
    pull_request = OWN_ISSUE | {"pull_request": {}}
    cases: list[tuple[str, list[Json], list[Json], list[str]]] = [
        ("every job passed", [PASSED, REPORTING], [], []),
        ("every job passed, issue open", [PASSED, REPORTING], [OWN_ISSUE], CLOSES),
        ("a job failed", [PASSED, FAILED, GATE], [], OPENS),
        ("a job failed again", [FAILED, GATE], [OWN_ISSUE], COMMENTS),
        ("a job timed out", [TIMED_OUT, GATE], [], OPENS),
        ("a started job was stopped", [STOPPED, GATE], [], OPENS),
        ("only a runner was missing", [PASSED, NO_RUNNER, GATE], [], []),
        ("only a runner was missing, issue open", [NO_RUNNER, GATE], [OWN_ISSUE], []),
        ("every job was skipped, issue open", [SKIPPED, REPORTING], [OWN_ISSUE], []),
        ("a failure beside a missing runner", [FAILED, NO_RUNNER, GATE], [], OPENS),
        ("another issue open", [FAILED], [other_title], OPENS),
        ("a pull request with the title", [FAILED], [pull_request], OPENS),
    ]
    failures = [name for name, jobs, issues, expected in cases if writes_for(jobs, issues) != expected]
    if "[Mac](https://x/1): failure" not in failure_text([FAILED], "https://x/run"):
        failures.append("the text names the failed job with its link")
    newer_runs: list[tuple[str, dict[int, list[Json]], bool]] = [
        ("the newest run speaks", {3: [PASSED], 4: [FAILED, GATE]}, False),
        ("a run speaks while a newer one is still going", {}, False),
        ("an older run doesn't once a newer one passed", {4: [FAILED, GATE], 5: [PASSED]}, True),
        ("an older run doesn't once a newer one failed", {5: [FAILED, NO_RUNNER, GATE]}, True),
        ("a newer run that only lacked a runner changes nothing", {5: [PASSED, NO_RUNNER, GATE]}, False),
        ("a newer run that skipped every job changes nothing", {5: [SKIPPED, REPORTED]}, False),
        ("nor does one with no job", {5: []}, False),
        ("a run that proved something counts behind one that didn't", {6: [NO_RUNNER, GATE], 5: [PASSED]}, True),
        (
            "so does one behind a full page of them",
            {5: [FAILED]} | {number: [] for number in range(6, 6 + PAGE_SIZE)},
            True,
        ),
        ("an earlier attempt of a newer run counts", {5: [FAILED, NO_RUNNER | {"run_attempt": 2}]}, True),
        (
            "a pass in one attempt doesn't hide the runner missing in it",
            {5: [PASSED, NO_RUNNER, SKIPPED | {"run_attempt": 2}]},
            False,
        ),
    ]
    failures += [name for name, ended, expected in newer_runs if superseded_by(ended) != expected]
    for failure in failures:
        print(f"Self-check failed: {failure}", file=sys.stderr)
    if not failures:
        print("Every case passed.")
    return 1 if failures else 0


def main() -> int:
    """Reports the run, or runs the self-check; returns the exit status."""
    if sys.argv[1:] == ["--self-check"]:
        return self_check()
    parser = argparse.ArgumentParser(description="Keeps one issue open while a scheduled run fails.")
    parser.add_argument("--title", required=True, help="the issue's title")
    parser.add_argument("--gate", action="append", default=[], help="a job that only reports others")
    arguments = parser.parse_args()
    return report(arguments.title, frozenset(arguments.gate))


if __name__ == "__main__":
    sys.exit(main())
