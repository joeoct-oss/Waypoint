#!/usr/bin/env python3
#
#  check-reviewer-approvals.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Fails a pull request until both review bots approve its head commit (Yousef, 2026-11-30).

Gitar and CodeRabbit are the reviewers that approve a merge, and a pull request stays blocked
until both have. Main's ruleset can ask for a number of approvals but can't name the reviewers,
so this script, run as the required "Reviewer approvals" check when main's merge queue tests the
pull request, and as "Reviewer approvals so far" on the pull request itself, is the one home for
these rules:

- Each reviewer in REQUIRED_REVIEWERS must approve. A reviewer is matched by its bot login and
  by GitHub's own Bot account type, which no person's account can have.
- A reviewer's standing is its latest review that approves, requests changes or was dismissed,
  as on GitHub's own page. A later review that only comments changes nothing.
- The approval must be of the pull request's head commit, read from GitHub when the check runs,
  not from the event that started it. Main's ruleset also dismisses approvals on each push.
- When HEAD_COMMIT names a commit, the approval must be of that commit instead, so the merge
  queue binds the verdict to the commit its merge group merges, whatever the head is by then.
- A person's approval never stands in for a bot's.
- The run summary says, for each reviewer, whether it approved, and if not, what it did last.
- Main's check runs the copy of this script on the pull request's base branch, so a pull
  request can't change the rules by editing this script.

It only reads the pull request and its reviews through the API, and runs no code from them.
Python 3 and the GitHub CLI, both on the runner.

Usage: check-reviewer-approvals.py               reads GH_TOKEN, GITHUB_REPOSITORY,
                                                 PULL_REQUEST_NUMBER and, if set, HEAD_COMMIT
       check-reviewer-approvals.py --self-check  runs its own cases and exits
"""

import contextlib
import io
import json
import os
import shutil
import subprocess
import sys

# Each required reviewer's login, and the name the summary gives it.
REQUIRED_REVIEWERS = {
    "coderabbitai[bot]": "CodeRabbit",
    "gitar-bot[bot]": "Gitar",
}
# The review states that set a reviewer's standing. COMMENTED and PENDING don't.
DECIDING_STATES = {"APPROVED", "CHANGES_REQUESTED", "DISMISSED"}
GITHUB_CLI = shutil.which("gh") or "gh"


def standing(reviews, login, head_commit):
    """(approved, reason) for one reviewer. reviews is GitHub's list, oldest first."""
    deciding = [
        review
        for review in reviews
        if (review.get("user") or {}).get("login") == login
        and (review.get("user") or {}).get("type") == "Bot"
        and review.get("state") in DECIDING_STATES
    ]
    if not deciding:
        return False, "hasn't approved or requested changes yet"
    latest = deciding[-1]
    state = latest["state"]
    reviewed_commit = latest.get("commit_id") or ""
    if state == "CHANGES_REQUESTED":
        return False, f"requested changes on {reviewed_commit[:7]}"
    if state == "DISMISSED":
        return False, f"its review of {reviewed_commit[:7]} was dismissed, so it must review again"
    if reviewed_commit != head_commit:
        return False, f"approved {reviewed_commit[:7]}, not the head commit {head_commit[:7]}"
    return True, f"approved the head commit {head_commit[:7]}"


def verdict(reviews, head_commit):
    """(passed, lines): whether every required reviewer approved, and one line for each."""
    lines = []
    passed = True
    for login, name in REQUIRED_REVIEWERS.items():
        approved, reason = standing(reviews, login, head_commit)
        passed = passed and approved
        mark = "approved" if approved else "missing"
        lines.append(f"- {name} ({login}): {mark}, {reason}.")
    return passed, lines


def github_api(path, paginate=False):
    """GET one API path with the runner's GitHub CLI, which reads the token from GH_TOKEN.

    With paginate, every page's list is joined into one.
    """
    arguments = [GITHUB_CLI, "api", "--method", "GET", path]
    if paginate:
        arguments[2:2] = ["--paginate", "--slurp"]
    # The arguments are this script's own: a fixed API path and a checked number. A failed call
    # exits with gh's own message, so a red check says why.
    try:
        output = subprocess.run(arguments, check=True, capture_output=True, text=True).stdout  # noqa: S603
    except subprocess.CalledProcessError as error:
        sys.exit(f"gh api {path} failed ({error.returncode}): {error.stderr.strip()}")
    pages = json.loads(output)
    return [item for page in pages for item in page] if paginate else pages


def head_commit(repository, number):
    """The SHA of the pull request's head commit."""
    return github_api(f"repos/{repository}/pulls/{number}")["head"]["sha"]


def pull_request_reviews(repository, number):
    """Every review of the pull request, oldest first."""
    return github_api(f"repos/{repository}/pulls/{number}/reviews?per_page=100", paginate=True)


def write_summary(text, path):
    """Adds a line to the run summary at path, when the run has one."""
    if path:
        with open(path, "a", encoding="utf-8") as summary:
            summary.write(text + "\n")


def is_commit_sha(text):
    """Whether the text is a full, lowercase hexadecimal commit SHA."""
    return len(text) == 40 and all(c in "0123456789abcdef" for c in text)


def commit_to_check(expected, read_head):
    """The commit the approvals must be of: HEAD_COMMIT when it is set, which must then be a full
    commit SHA, else the pull request's head as `read_head()` reads it now."""
    if not expected:
        return read_head()
    if not is_commit_sha(expected):
        sys.exit(f"HEAD_COMMIT isn't a full commit SHA: {expected!r}")
    return expected


def run(environment=os.environ, read_head=head_commit, read_reviews=pull_request_reviews):
    """Checks the reviews of the pull request the environment names, and exits with the verdict.

    read_head and read_reviews take the repository and number; the self-check stubs them."""
    number = environment["PULL_REQUEST_NUMBER"]
    if not number.isdigit():
        sys.exit(f"PULL_REQUEST_NUMBER isn't a number: {number!r}")
    repository = environment["GITHUB_REPOSITORY"]
    commit = commit_to_check(environment.get("HEAD_COMMIT", ""), lambda: read_head(repository, number))
    reviews = read_reviews(repository, number)
    passed, lines = verdict(reviews, commit)
    heading = (
        "Both review bots approved the head commit."
        if passed
        else "Waiting for both review bots to approve the head commit."
    )
    report = "\n".join([f"### Reviewer approvals: #{number}", "", heading, "", *lines])
    print(report)
    write_summary(report, environment.get("GITHUB_STEP_SUMMARY"))
    if not passed:
        print(
            "::error::Gitar and CodeRabbit must both approve the head commit. On the pull "
            "request this check runs again after each review; a pull request the merge queue "
            "dropped joins it again once both have.",
            file=sys.stderr,
        )
        sys.exit(1)


HEAD = "a" * 40
OLD = "b" * 40


def review(login, state, commit=HEAD, account_type="Bot"):
    """A review as the API returns it, with only the fields the verdict reads."""
    return {"user": {"login": login, "type": account_type}, "state": state, "commit_id": commit}


RABBIT = "coderabbitai[bot]"
GITAR = "gitar-bot[bot]"

# (reviews oldest first, expected pass, promise)
CASES = [
    ([review(RABBIT, "APPROVED"), review(GITAR, "APPROVED")], True, "both bots approving the head commit passes"),
    ([review(RABBIT, "APPROVED")], False, "CodeRabbit's approval alone fails"),
    ([review(GITAR, "APPROVED")], False, "Gitar's approval alone fails"),
    ([], False, "no reviews fail"),
    ([review(RABBIT, "APPROVED"), review(GITAR, "APPROVED", OLD)], False, "an approval of an older commit fails"),
    (
        [review(RABBIT, "APPROVED"), review(GITAR, "APPROVED"), review(GITAR, "CHANGES_REQUESTED")],
        False,
        "changes requested after an approval fail",
    ),
    (
        [review(RABBIT, "CHANGES_REQUESTED"), review(RABBIT, "APPROVED"), review(GITAR, "APPROVED")],
        True,
        "an approval after changes were requested passes",
    ),
    (
        [
            review(RABBIT, "APPROVED"),
            review(RABBIT, "COMMENTED"),
            review(GITAR, "APPROVED"),
            review(GITAR, "COMMENTED"),
        ],
        True,
        "a later comment-only review keeps the approval",
    ),
    (
        [
            review(RABBIT, "APPROVED"),
            review(GITAR, "APPROVED", OLD),
            review(GITAR, "DISMISSED", OLD),
            review(GITAR, "COMMENTED"),
        ],
        False,
        "a dismissed approval followed by only a comment fails",
    ),
    (
        [review(RABBIT, "APPROVED"), review(GITAR, "APPROVED"), review(GITAR, "PENDING")],
        True,
        "a later pending review keeps the approval",
    ),
    ([review(RABBIT, "APPROVED"), review(GITAR, "PENDING")], False, "a pending review alone fails"),
    ([review(RABBIT, "APPROVED"), review(GITAR, "DISMISSED")], False, "a dismissed review fails"),
    (
        [review(RABBIT, "APPROVED"), review("JoeOCT91", "APPROVED", account_type="User")],
        False,
        "a person's approval doesn't stand in for Gitar's",
    ),
    (
        [review(RABBIT, "APPROVED"), review(GITAR, "APPROVED", account_type="User")],
        False,
        "an account that isn't a bot can't pass as one",
    ),
    (
        [review(RABBIT, "APPROVED"), {"user": None, "state": "APPROVED", "commit_id": HEAD}, review(GITAR, "APPROVED")],
        True,
        "a review from a deleted account is skipped",
    ),
]


def self_check():
    """Runs the script's own cases, and exits with a failure when one fails."""
    failures = 0
    for reviews, expected, promise in CASES:
        found, lines = verdict(reviews, HEAD)
        if found != expected:
            failures += 1
            print(f"FAIL: {promise}: expected {expected}, got {found}", *lines, sep="\n  ", file=sys.stderr)
    lines = verdict([review(RABBIT, "APPROVED", OLD)], HEAD)[1]
    if "not the head commit" not in lines[0] or "hasn't approved" not in lines[1]:
        failures += 1
        print("FAIL: the summary says why each reviewer is missing", *lines, sep="\n  ", file=sys.stderr)
    if not is_commit_sha(HEAD) or is_commit_sha(HEAD[:7]) or is_commit_sha("g" * 40):
        failures += 1
        print("FAIL: HEAD_COMMIT takes only a full commit SHA", file=sys.stderr)
    failures += commit_selection_failures()
    if failures:
        sys.exit(1)
    print(f"All {len(CASES) + 6} cases pass.")


def commit_selection_failures():
    """Pins which commit the approvals must be of, with the live head stubbed. Returns the number
    of failed cases."""
    failures = 0
    approved_old = [review(RABBIT, "APPROVED", OLD), review(GITAR, "APPROVED", OLD)]

    def live_head():
        return HEAD

    # HEAD_COMMIT set: approvals of it pass although the live head has moved on.
    if not verdict(approved_old, commit_to_check(OLD, live_head))[0]:
        failures += 1
        print("FAIL: approvals of HEAD_COMMIT pass when the live head differs", file=sys.stderr)
    # No HEAD_COMMIT: the live head decides, so the same approvals of an older commit fail.
    if verdict(approved_old, commit_to_check("", live_head))[0]:
        failures += 1
        print("FAIL: without HEAD_COMMIT the live head decides", file=sys.stderr)
    # The same two promises through run itself, with the API stubbed: it exits 1 on a failure.
    environment = {"PULL_REQUEST_NUMBER": "1", "GITHUB_REPOSITORY": "owner/repository"}
    for head_commit_value, expected, promise in [
        (OLD, True, "run checks the approvals against HEAD_COMMIT"),
        ("", False, "run checks the approvals against the live head without HEAD_COMMIT"),
    ]:
        passed = run_passes(
            {**environment, "HEAD_COMMIT": head_commit_value},
            lambda _repository, _number: HEAD,
            lambda _repository, _number: approved_old,
        )
        if passed != expected:
            failures += 1
            print(f"FAIL: {promise}", file=sys.stderr)
    return failures


def run_passes(environment, read_head, read_reviews):
    """Whether run passes with the given environment and stubbed API, its report silenced."""
    output = io.StringIO()
    try:
        with contextlib.redirect_stdout(output), contextlib.redirect_stderr(output):
            run(environment, read_head, read_reviews)
    except SystemExit as exit_:
        return exit_.code in (None, 0)
    return True


def main():
    """Checks the pull request, or runs the self-check."""
    if sys.argv[1:] == ["--self-check"]:
        self_check()
    else:
        run()


if __name__ == "__main__":
    main()
