#!/usr/bin/env python3
#
#  ci-legs.py
#  Waypoint
#
#  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
#  Copyright © 2026 Yousef Mohamed. MIT License.
#

"""Decides which legs of the checks workflow (checks.yml) a pull request's run needs, so a change
runs only the checks that read the files it touched. The legs are the build of every target
("Build all targets"), the Linux checks and the Apple tests. LEG_RULES below, their one home, says
which files each leg reads. It replaces the docs-only rule: a change that touches only files no
leg reads runs the fast checks and SonarQube, and every leg's gate reports a pass.

A leg is skipped in two cases:
- Nothing it reads changed in the pull request: every file in the diff from the base is one no
  leg reads (Markdown outside the DocC catalog, review tool config, Example/quarantine.json and
  the like) or one only other legs read.
- It already passed on an earlier commit of this pull request, and nothing it reads changed
  since, on the pull request or on the base (base_changes). This is what a merge from main that
  brings only Markdown or config gets: the tests that passed before the merge stay valid. The
  earlier commits are the pull request's own, followed by first parent from the head, newest
  first, up to MAX_COMMITS; the result is the leg's check run on that commit, made by GitHub
  Actions and read with the run's GITHUB_TOKEN. The build leg is never reused: it is the pull
  request's proof that every target compiles, and it is minutes long.
A file that no rule names reads as every leg's, so a new kind of file runs everything until it is
given a rule. A push to main, or any failure to read the diff, runs every leg. A merge group in
main's merge queue is read as a pull request is, its base the main commit it was built on; its
earlier commits are the queue entries ahead of it, whose passes count as a pull request's own do.
The Linux leg of a merge group can also reuse the pass on the head of the pull request the group
was made for (named in MERGE_GROUP_REF), when nothing the leg reads differs between that head
and the group, on either side or on the base since the pull request forked. Only the Linux leg:
the Apple tests run in full in the merge queue, so a pull request's Apple pass is never reused
there.

A skipped leg still reports its required gate, as a pass (checks.yml, ci.yml, apple.yml). The
other jobs of a skipped leg don't run.

The Linux leg's tests on Swift 6.2, the floor, are to run only in the merge queue, so a pass
reused there doesn't cover them: `older-swift` is true when the Linux leg reads a file the change
touches, whether or not it reuses a pass.

Writes `<leg>=true|false` and `older-swift=true|false` lines to GITHUB_OUTPUT and a table of the
decisions to GITHUB_STEP_SUMMARY, when those are set. Python 3, nothing else.

Usage: ci-legs.py                reads BASE_SHA, HEAD_SHA, GITHUB_REPOSITORY, GITHUB_TOKEN and,
                                 for a merge group, MERGE_GROUP_REF
       ci-legs.py --self-check   runs its own cases and exits
"""

import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request

BUILD, LINUX, APPLE = "build", "linux", "apple"
LEGS = (BUILD, LINUX, APPLE)
ALL = frozenset(LEGS)

# The first rule whose pattern matches a changed path gives the legs that read it. A path no rule
# matches reads as every leg's: the package's sources, tests and manifests fall there on purpose,
# as do checks.yml and this script, which decide how every leg runs.
LEG_RULES = [
    # The DocC catalogs, the docs theme and the docs build: the macOS build builds the docs.
    (r"Sources/[^/]+/[^/]+\.docc/.*|docs-theme/.*|scripts/(build-docs\.sh|shorten-sidebar-titles\.py)", {BUILD}),
    # Read by no leg: Markdown outside a DocC catalog, licence, review tool and service config,
    # and the quarantine list, which only relaxes the Apple tests' verdict and whose rules the
    # fast checks prove (scripts/check-flaky-tests.sh).
    (r"(.*/)?[^/]+\.md|LICENSE|\.gitignore|\.coderabbit\.yaml|\.coderabbit/.*|\.gitar/.*", set()),
    (r"codecov\.yml|sonar-project\.properties|Example/quarantine\.json", set()),
    # The lint config: lint runs in the fast checks on every pull request.
    (r"\.swift-format|\.swiftlint\.yml|\.swiftlint-baseline\.json|ruff\.toml|\.rumdl\.toml", set()),
    (
        (
            r"\.github/(dependabot\.yml|actionlint\.yaml|allowed-actions\.txt|pull_request_template\.md"
            r"|zizmor\.yml|ISSUE_TEMPLATE/.*|assets/.*)"
        ),
        set(),
    ),
    # Workflows no leg calls on a pull request: the fast checks and SonarQube run on every one.
    (
        (
            r"\.github/workflows/(branch-name|pr-rules|board-automation|delete-unused-claude-branches"
            r"|publish-github-text|text-commit-pushed|codeql|codeql-swift|cache|reviewer-approvals)\.yml"
        ),
        set(),
    ),
    # Scripts the fast checks, SonarQube, the text publisher or the Mac run, never a leg.
    (
        (
            r"scripts/(lint|lint-tools|format|bootstrap|check-core-imports|check-comment-width"
            r"|check-concurrency|check-example-isolation|check-single-import|check-example-module-edges"
            r"|check-test-mac-lock|check-package-xcodebuild|check-merge-batch|check-flaky-tests"
            r"|check-public-text|check-coordinator-size|check-tuist-version|sonar-scan|test-mac"
            r"|merge-batch|deploy-docs)\.sh"
        ),
        set(),
    ),
    (
        (
            r"scripts/(check-pr-rules|check-reviewer-approvals|publish-github-text"
            r"|delete-unused-claude-branches|slowest-tests)\.py"
        ),
        set(),
    ),
    # One leg each.
    (r"\.github/workflows/ci\.yml|scripts/(core-coverage|test-linux)\.sh", {LINUX}),
    # The compile fixtures run in the Linux checks and in the Apple package tests.
    (r"scripts/check-compile-failures\.sh", {LINUX, APPLE}),
    (r"\.github/workflows/apple\.yml|scripts/judge-test-results\.sh", {APPLE}),
    (r"scripts/(ui-test-shards|flaky-tests)\.py", {APPLE}),
    # The example app, Tuist and the Apple build scripts: built by the macOS build, tested by the
    # Apple tests. Linux never builds the example app.
    (r"Example/.*|\.mise\.toml", {BUILD, APPLE}),
    (
        (
            r"scripts/(install-tuist|build-example-tests|check-selective-testing-hashes|package-xcodebuild"
            r"|own-warnings-as-errors|find-ci-simulator)\.sh"
        ),
        {BUILD, APPLE},
    ),
]
COMPILED_RULES = [(re.compile(pattern), frozenset(legs)) for pattern, legs in LEG_RULES]

# Each leg's check run, as GitHub names it: a job of checks.yml, or "<caller> / <job>" for a job
# of a called workflow.
CHECK_NAMES = {
    BUILD: "Build all targets",
    LINUX: "Linux checks / Linux build and tests",
    APPLE: "Apple platform checks / Apple builds and tests",
}
# Legs whose pass on an earlier commit is never reused (see the docstring).
NEVER_REUSED = frozenset({BUILD})
MAX_COMMITS = 15
# How long all check-run lookups together may take, in seconds, well inside the fast job's
# limit. Past it, every leg not yet shown to have passed runs.
LOOKUP_BUDGET = 60
# GitHub Actions' own app: a check run counts only when Actions made it, so no other app or
# integration can stand in for a leg that passed.
ACTIONS_APP_ID = 15368
# A merge group's branch names the pull request it was made for, last in the group.
MERGE_GROUP_BRANCH = re.compile(r"(?:refs/heads/)?gh-readonly-queue/.+/pr-(\d+)-[0-9a-f]{40}")
FULL_SHA = re.compile(r"[0-9a-f]{40}")


def legs_reading(path):
    for pattern, legs in COMPILED_RULES:
        if pattern.fullmatch(path):
            return legs
    return ALL


def legs_for(paths):
    """The legs that read at least one of the paths."""
    needed = set()
    for path in paths:
        needed |= legs_reading(path)
    return needed


def git(*args, check=True):
    """Runs git with an argument list and no shell. git comes from the runner's PATH, and the
    arguments are fixed flags and commit SHAs from the event or from git itself."""
    return subprocess.run(  # noqa: S603
        ["git", *args],  # noqa: S607
        check=check,
        capture_output=True,
        text=True,
    )


def changed_files(old, new):
    """The paths that differ between two commits. A rename counts as a deletion and an addition,
    so moving a file out of a leg's reach still runs that leg."""
    out = git("diff", "--no-renames", "--name-only", old, new).stdout
    return [line for line in out.splitlines() if line]


def base_changes(sha, base):
    """Every path a commit on the base touched since the commit forked from it. A run checks out
    the commit merged with the base of its time, which this can't see, so every base change since
    the fork counts, even one undone later: a pass is reused only when no base it could have been
    merged with changed what a leg reads."""
    fork = git("merge-base", sha, base).stdout.strip()
    # A merge's own changes count too: by default git log lists no files for a merge.
    out = git("log", "--no-renames", "--diff-merges=first-parent", "--format=", "--name-only", f"{fork}..{base}").stdout
    return sorted({line for line in out.splitlines() if line})


def earlier_commits(head, base):
    """The pull request's own earlier commits, newest first, following first parents from the
    head and stopping at the first one main already has."""
    out = git("rev-list", "--first-parent", f"--max-count={MAX_COMMITS + 1}", head).stdout
    commits = []
    for sha in out.split()[1:]:
        on_main = git("merge-base", "--is-ancestor", sha, base, check=False).returncode == 0
        if on_main:
            break
        commits.append(sha)
    return commits


def api_get(token, path):
    """GETs a path of the GitHub API as JSON. The API's address must be HTTPS, so no other scheme
    reaches urlopen."""
    api = os.environ.get("GITHUB_API_URL", "https://api.github.com")
    if not api.startswith("https://"):
        raise ValueError(f"GITHUB_API_URL isn't HTTPS: {api}")
    request = urllib.request.Request(  # noqa: S310 - the scheme is checked above
        f"{api}{path}", headers={"Authorization": f"Bearer {token}", "Accept": "application/vnd.github+json"}
    )
    with urllib.request.urlopen(request, timeout=10) as response:  # noqa: S310 - checked above
        data = json.load(response)
    if not isinstance(data, dict):
        # ValueError, not TypeError: a bad answer is a failed lookup, which passed() handles.
        raise ValueError(f"The API's answer for {path} isn't a JSON object")  # noqa: TRY004
    return data


def check_passed(repo, token, sha, leg):
    """Whether the leg's latest check run on the commit, made by GitHub Actions, passed."""
    query = urllib.parse.urlencode({"check_name": CHECK_NAMES[leg], "filter": "latest", "app_id": ACTIONS_APP_ID})
    runs = api_get(token, f"/repos/{repo}/commits/{sha}/check-runs?{query}").get("check_runs")
    if not isinstance(runs, list) or not all(isinstance(run, dict) for run in runs):
        raise ValueError(f"The check runs for {sha[:7]} aren't a list of objects")
    return any(run.get("conclusion") == "success" for run in runs)


def decide(changed, earlier, passed, delta, pull_request_head=""):
    """Maps each leg to (runs, reason). `changed` is the pull request's diff from its base,
    `earlier` its earlier commits newest first, `passed(sha, leg)` whether the leg passed there,
    and `delta(sha)` the files changed between that commit and the head. `pull_request_head`, for
    a merge group, is the head of its pull request, whose pass only the Linux leg reuses."""
    needed = legs_for(changed)
    decisions = {}
    for leg in LEGS:
        if leg not in needed:
            decisions[leg] = (False, "nothing it reads changed in this pull request")
            continue
        decisions[leg] = (True, "files it reads changed")
        if leg in NEVER_REUSED:
            continue
        if (
            leg == LINUX
            and pull_request_head
            and passed(pull_request_head, leg)
            and leg not in legs_for(delta(pull_request_head))
        ):
            decisions[leg] = (
                False,
                f"passed on the pull request's head {pull_request_head[:7]}, and nothing it reads differs from it",
            )
            continue
        for sha in earlier:
            if passed(sha, leg):
                if leg not in legs_for(delta(sha)):
                    decisions[leg] = (False, f"passed on {sha[:7]}, and nothing it reads changed since")
                break
    # On a pull request the Apple gate reports the Apple build checks (iOS device build, docs),
    # which run only after the build leg, so a change the Apple leg reads still builds.
    if decisions[APPLE][0] and not decisions[BUILD][0]:
        decisions[BUILD] = (True, "the Apple build checks run after it")
    return decisions


def run():
    base, head = os.environ.get("BASE_SHA", ""), os.environ.get("HEAD_SHA", "")
    if not base or not head:
        return dict.fromkeys(LEGS, (True, "not a pull request")), True
    repo, token = os.environ["GITHUB_REPOSITORY"], os.environ.get("GITHUB_TOKEN", "")
    changed = changed_files(base, "HEAD")
    print("Changed files:", *changed, sep="\n  ")

    # One failed lookup, or the lookups running past LOOKUP_BUDGET, stops the rest, so a slow or
    # broken API can't hold the job past its timeout: every leg not yet shown to have passed runs.
    lookups = {"failed": False, "deadline": time.monotonic() + LOOKUP_BUDGET}

    def passed(sha, leg):
        if lookups["failed"] or not token:
            return False
        if time.monotonic() > lookups["deadline"]:
            lookups["failed"] = True
            print(f"Check-run lookups took over {LOOKUP_BUDGET} s, so the rest count as not passed.", file=sys.stderr)
            return False
        try:
            return check_passed(repo, token, sha, leg)
        except (OSError, ValueError, KeyError, TypeError) as error:
            lookups["failed"] = True
            print(
                f"Couldn't read {leg} on {sha[:7]}, so it and every later lookup count as not passed: {error}",
                file=sys.stderr,
            )
            return False

    def delta(sha):
        return changed_files(sha, "HEAD") + base_changes(sha, base)

    pull_request_head = merge_group_pull_request_head(repo, token)
    decisions = decide(changed, earlier_commits(head, base), passed, delta, pull_request_head)
    return decisions, LINUX in legs_for(changed)


def merge_group_pull_request_head(repo, token):
    """The head commit of the pull request a merge group was made for, fetched so git can diff
    it, or "" when this isn't a merge group or the head can't be read, so nothing is reused."""
    found = MERGE_GROUP_BRANCH.fullmatch(os.environ.get("MERGE_GROUP_REF", ""))
    if not found or not token:
        return ""
    try:
        sha = pull_request_head_sha(repo, token, found.group(1))
        if git("cat-file", "-e", f"{sha}^{{commit}}", check=False).returncode != 0:
            git("fetch", "--quiet", "--no-tags", "origin", sha)
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        print(f"Couldn't read the pull request's head, so its pass isn't reused: {error}", file=sys.stderr)
        return ""
    print(f"The merge group's pull request is #{found.group(1)}, head {sha[:7]}.")
    return sha


def pull_request_head_sha(repo, token, number):
    """The head commit's full SHA of pull request `number`, or a ValueError when the answer names
    none."""
    head = api_get(token, f"/repos/{repo}/pulls/{number}").get("head")
    sha = head.get("sha") if isinstance(head, dict) else None
    if not isinstance(sha, str) or not FULL_SHA.fullmatch(sha):
        raise ValueError(f"Pull request #{number} names no head commit")
    return sha


def report(decisions, older_swift):
    lines = ["## Which checks run", "", "| Checks | Run | Why |", "| --- | --- | --- |"]
    for leg, (runs, reason) in decisions.items():
        lines.append(f"| {leg} | {'yes' if runs else 'skipped'} | {reason} |")
        print(f"{leg}: {'runs' if runs else 'skipped'}, {reason}")
    lines.append(f"\nSwift 6.2 in the merge queue: {'yes' if older_swift else 'skipped'}.")
    print(f"older-swift: {'runs' if older_swift else 'skipped'} in the merge queue")
    outputs = [f"{leg}={str(runs).lower()}" for leg, (runs, _) in decisions.items()]
    outputs.append(f"older-swift={str(older_swift).lower()}")
    for name, text in (("GITHUB_OUTPUT", outputs), ("GITHUB_STEP_SUMMARY", lines)):
        if os.environ.get(name):
            with open(os.environ[name], "a", encoding="utf-8") as out:
                out.write("\n".join(text) + "\n")


# The identity and settings of the self-check's own commits, so they need no git config.
SELF_CHECK_GIT_SETTINGS = (
    "-c",
    "user.name=Check",
    "-c",
    "user.email=check@example.invalid",
    "-c",
    "commit.gpgsign=false",
)


def merge_change_counts():
    """Builds a small repository where one merge on the base changes a source file and a later
    merge undoes it, and checks that base_changes still lists the file."""
    with tempfile.TemporaryDirectory() as repo:

        def run_git(*args):
            return git("-C", repo, *SELF_CHECK_GIT_SETTINGS, *args).stdout.strip()

        def write(path, text):
            target = pathlib.Path(repo, path)
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(text, encoding="utf-8")

        run_git("init", "-q", "-b", "main")
        write("Sources/a.swift", "one\n")
        run_git("add", ".")
        run_git("commit", "-qm", "fork")
        run_git("checkout", "-qb", "feature")
        write("README.md", "feature\n")
        run_git("add", ".")
        run_git("commit", "-qm", "feature")
        sha = run_git("rev-parse", "HEAD")
        for step, text in (("1", "changed\n"), ("2", "one\n")):
            run_git("checkout", "-q", "main")
            run_git("checkout", "-qb", f"side{step}")
            write(f"side{step}.md", step)
            run_git("add", ".")
            run_git("commit", "-qm", f"side {step}")
            run_git("checkout", "-q", "main")
            run_git("merge", "-q", "--no-ff", "--no-commit", f"side{step}")
            write("Sources/a.swift", text)
            run_git("add", ".")
            run_git("commit", "-qm", f"merge {step}")
        base = run_git("rev-parse", "main")
        here = os.getcwd()
        os.chdir(repo)  # base_changes runs git in the working directory.
        try:
            return "Sources/a.swift" in base_changes(sha, base)
        finally:
            os.chdir(here)


# Paths and the legs that read them, for the self-check.
CLASSIFY_CASES = [
    (["CHANGELOG.md", ".gitignore", "LICENSE"], set()),
    (["README.md", "TESTING.md", "Example/README.md", "docs/notes.md"], set()),
    ([".coderabbit.yaml", ".coderabbit/instructions/swift-style.md", ".gitar/review/review.md"], set()),
    ([".swiftlint.yml", ".swift-format", "scripts/lint.sh", "codecov.yml"], set()),
    (["Example/quarantine.json"], set()),
    ([".github/pull_request_template.md", ".github/allowed-actions.txt"], set()),
    ([".github/workflows/pr-rules.yml", "scripts/check-pr-rules.py"], set()),
    ([".github/workflows/publish-github-text.yml", ".github/workflows/text-commit-pushed.yml"], set()),
    (["ruff.toml", ".rumdl.toml", ".github/zizmor.yml"], set()),
    ([".github/workflows/codeql.yml", ".github/workflows/codeql-swift.yml", ".github/workflows/cache.yml"], set()),
    ([".github/workflows/reviewer-approvals.yml", "scripts/check-reviewer-approvals.py"], set()),
    (["scripts/check-coordinator-size.sh", "scripts/sonar-scan.sh", "scripts/check-flaky-tests.sh"], set()),
    (["Sources/WaypointCore/Router.swift"], ALL),
    (["Sources/Waypoint/StackView.swift"], ALL),
    (["Tests/WaypointCoreTests/RouterTests.swift"], ALL),
    (["Tests/CompileFailures/missing.swift"], ALL),
    (["Package.swift"], ALL),
    (["Package.resolved"], ALL),
    ([".swift-version"], ALL),
    ([".github/workflows/checks.yml"], ALL),
    (["scripts/ci-legs.py"], ALL),
    (["Sources/Waypoint/Waypoint.docc/Articles/Guide.md"], {BUILD}),
    (["Sources/WaypointCore/WaypointCore.docc/Resources/step.swift"], {BUILD}),
    (["docs-theme/waypoint.css", "scripts/build-docs.sh"], {BUILD}),
    ([".github/workflows/ci.yml", "scripts/core-coverage.sh"], {LINUX}),
    (["scripts/check-compile-failures.sh"], {LINUX, APPLE}),
    ([".github/workflows/apple.yml", "scripts/judge-test-results.sh"], {APPLE}),
    (["scripts/ui-test-shards.py"], {APPLE}),
    (["Example/WaypointExample/App.swift"], {BUILD, APPLE}),
    (["Example/WaypointExampleUITests/StackTests.swift"], {BUILD, APPLE}),
    (["Example/Project.swift", ".mise.toml"], {BUILD, APPLE}),
    (["scripts/build-example-tests.sh", "scripts/install-tuist.sh"], {BUILD, APPLE}),
    (["Sources/a.md/x.swift"], ALL),
]

# The pull request's changed files, its earlier commits and which legs run, for the self-check.
# c1 and c2 passed the Linux and Apple legs; c1 is followed only by Markdown, c2 by code.
CODE = ["Sources/a.swift"]
FLOW_CASES = [
    # A merge from main that brings only Markdown or config reuses the Linux and Apple passes on
    # the commit before it; the build still runs.
    (CODE, ["c1"], {BUILD: True, LINUX: False, APPLE: False}),
    # A newer commit that changed code runs again, even if an older one passed.
    (CODE, ["c2", "c1"], {BUILD: True, LINUX: True, APPLE: True}),
    # The first push of a pull request that changes only Markdown or config runs no leg.
    (["README.md"], [], {BUILD: False, LINUX: False, APPLE: False}),
    # A change only the Apple leg reads still builds: the Apple build checks run after the build.
    (["scripts/judge-test-results.sh"], [], {BUILD: True, LINUX: False, APPLE: True}),
    # A DocC change builds the docs and tests nothing.
    (["Sources/Waypoint/Waypoint.docc/Guide.md"], [], {BUILD: True, LINUX: False, APPLE: False}),
]
FLOW_PASSES = {
    "c1": {BUILD, LINUX, APPLE},
    "c2": {BUILD, LINUX, APPLE},
    "head": {BUILD, LINUX, APPLE},
    "moved": {BUILD, LINUX, APPLE},
}
FLOW_DELTAS = {
    "c1": [".gitignore", "CHANGELOG.md"],
    "c2": ["Sources/a.swift"],
    "head": ["CHANGELOG.md"],
    "moved": ["Sources/b.swift"],
}
# A merge group's changed files, earlier commits and pull request head, and which legs run.
GROUP_CASES = [
    # The pull request's head passed Linux and only Markdown differs: Linux is reused, and the
    # build and the Apple tests run, since a pull request's Apple pass is never reused there.
    (CODE, [], "head", {BUILD: True, LINUX: False, APPLE: True}),
    # Code differs between the head and the group: Linux runs again.
    (CODE, [], "moved", {BUILD: True, LINUX: True, APPLE: True}),
    # No head could be read: nothing is reused from it.
    (CODE, [], "", {BUILD: True, LINUX: True, APPLE: True}),
]
# Merge group branches and the pull request number they name, or None.
GROUP_BRANCHES = [
    ("refs/heads/gh-readonly-queue/main/pr-126-" + "a" * 40, "126"),
    ("gh-readonly-queue/main/pr-7-" + "0123456789" * 4, "7"),
    ("refs/heads/main", None),
    ("refs/heads/gh-readonly-queue/main/pr-126-abc", None),
    ("refs/heads/gh-readonly-queue/main/pr-x-" + "a" * 40, None),
]


def classification_failures():
    return [(paths, legs_for(paths), want) for paths, want in CLASSIFY_CASES if legs_for(paths) != want]


def flow_failures():
    failures = []
    cases = [(changed, earlier, "", want) for changed, earlier, want in FLOW_CASES] + GROUP_CASES
    for changed, earlier, head, want in cases:
        got = decide(
            changed, earlier, lambda sha, leg: leg in FLOW_PASSES.get(sha, set()), lambda sha: FLOW_DELTAS[sha], head
        )
        runs = {leg: decision[0] for leg, decision in got.items()}
        if runs != want:
            failures.append((changed, earlier, head, runs, want))
    for branch, want in GROUP_BRANCHES:
        found = MERGE_GROUP_BRANCH.fullmatch(branch)
        if (found.group(1) if found else None) != want:
            failures.append(("merge group branch", branch, want))
    return failures


def self_check():
    failures = classification_failures() + flow_failures()
    if not merge_change_counts():
        failures.append(("a base merge that changes a file and a later one that undoes it",))
    for failure in failures:
        print("Self-check failed:", *failure, file=sys.stderr)
    total = len(CLASSIFY_CASES) + len(FLOW_CASES) + len(GROUP_CASES) + len(GROUP_BRANCHES) + 1
    print(f"{total - len(failures)} of {total} cases passed.")
    return 1 if failures else 0


def main():
    if sys.argv[1:] == ["--self-check"]:
        return self_check()
    try:
        decisions, older_swift = run()
    except (subprocess.CalledProcessError, OSError) as error:
        print(f"::warning::Couldn't work out the changed files, so every check runs: {error}")
        decisions, older_swift = dict.fromkeys(LEGS, (True, "changed files unknown")), True
    report(decisions, older_swift)
    return 0


if __name__ == "__main__":
    sys.exit(main())
