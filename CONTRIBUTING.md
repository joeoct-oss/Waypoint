# Contributing to Waypoint

Thank you for helping. This guide covers how changes are made: tests first, where they run, the code style, and how a pull request goes from branch to `main`.

## Setup

Tool versions are pinned in [`.mise.toml`](.mise.toml), and [`mise.lock`](mise.lock) holds each one's download and checksum. On a Mac with Apple silicon, run `brew install mise`, then `scripts/bootstrap.sh`; on Linux, run `scripts/bootstrap.sh` alone. [Its header](scripts/bootstrap.sh) says what it installs on each. The locks cover Apple silicon Macs and 64-bit Linux, so an Intel Mac can't run the setup. mise's locked install also asks for a lock entry for each tool in your own global mise config: lock those with `mise lock --global`, or set `locked_scopes = ["project"]` under `[settings]` in that global config, since mise reads the setting only there.

## Start with an issue

Every change starts from an issue. Report a bug or ask for a change in this repo's Issues tab; maintainers plan the work privately and link it back to your issue. Name the branch after the issue:

```text
<type>/<issue-number>-<short-kebab-description>
```

The type is one lowercase word that names the kind of work. The list is open: `feature`, `fix`, `docs`, `test`, `refactor`, `chore`, `ci` and `spike` are common ones, and any other plain word that fits is fine. For example `feature/12-typed-routes` or `fix/31-sheet-dismiss-crash`. After the number comes a short plain-English phrase, two to five words, that a person understands at a glance. Leave out decision, plan and issue numbers and code ids: `docs/251-explain-coordinators-and-renderers`, not `docs/251-align-docs-with-plan-17-and-18`.

## Test first

- **Unit tests come first.** Write the test, watch it fail, then write the code that makes it pass. Unit tests use Swift Testing.
- **UI tests cover what a person sees.** Anything visible, such as a push animation, a sheet or a tab switch, gets an XCUITest in the example app. If a change needs no UI test, say why in the pull request.
- **Navigation logic belongs in `WaypointCore`**, where it can be tested without a simulator.
- **Which tests run where** is in [TESTING.md](TESTING.md).

## Running tests

[TESTING.md](TESTING.md) is the one home for running the tests: which layers run on Linux, on a Mac and on GitHub's macOS runners ([Where each test runs](TESTING.md#1-where-each-test-runs)), which run is needed while working, before a merge and before a tag, the simulators, the exact steps, and what to do when a run fails. In short, `scripts/test-linux.sh` runs the core on Linux, and `scripts/test-mac.sh [quick|full|release|coverage]` runs the renderers and the example app's unit and UI tests on a Mac. What CI runs on a pull request and in the merge queue is in [TESTING.md: On pull requests (CI)](TESTING.md#on-pull-requests-ci). Once Tuist has generated the example app, the repository root holds Tuist's project for the package (`Waypoint.xcodeproj` and `Derived/`, ignored by git), and a plain `xcodebuild -scheme Waypoint-Package` finds no scheme there: run the package's scheme through `scripts/package-xcodebuild.sh <xcodebuild arguments>`, which moves that project aside and puts it back. The test and docs scripts do.

## Website

The website is a static site on Cloudflare Pages at <https://waypoint.yousefmohamed.com>: the start page, the DocC documentation under `/documentation/`, the tutorials overview, the examples, and a sitemap, `robots.txt` and `llms.txt` for search and answer engines. Build it on a Mac, so the SwiftUI and UIKit pages have their symbols, then upload it:

```sh
scripts/build-docs.sh
scripts/deploy-docs.sh
```

`scripts/build-docs.sh` has DocC build the documentation's data, then the [Astro](https://astro.build) project in the [`site`](site) folder builds every page from that data as static HTML, so a page reads the same to a person, a search engine and an answer engine. The build needs the Node.js version that `site/package.json` names, installs exactly the packages of `site/package-lock.json`, and fails on a link that leads nowhere. [`site/README.md`](site/README.md) is the map of that folder: the design tokens, the strings, the components, where to change what, and how to work on the site with a local preview. [TESTING.md](TESTING.md#1-where-each-test-runs) says what `scripts/check-site.sh` checks, and where.

The deploy reads a Cloudflare API token (Account, Cloudflare Pages, Edit) and the account ID from `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID`, as set in the project's cloud environment, which allows `api.cloudflare.com`. On a Mac without them it falls back to the Keychain items `waypoint-cloudflare-api-token` and `waypoint-cloudflare-account-id`. Never commit either value. Set `WAYPOINT_DOCS_PROJECT` to use a Pages project other than `waypoint-docs`.

## Code style

The code style comes from the organization's shared rules, which CodeRabbit and Gitar read at review time; each rule names the tool or review that checks it. Waypoint's own rules, such as coordinator names, the example app's isolation and the single import, are in [`.coderabbit/instructions/`](.coderabbit/instructions/). The lint and format settings are the organization's shared ones, unchanged copies such as [`.swift-format`](.swift-format) and [`.swiftlint-shared.yml`](.swiftlint-shared.yml), whose comments name the rule each setting enforces; Waypoint's own [`.swiftlint.yml`](.swiftlint.yml), [`ruff.toml`](ruff.toml) and [`pyrightconfig.json`](pyrightconfig.json) only point at them and name its folders. A shared file is changed where the organization keeps it, never here. Run `scripts/lint.sh` (swift-format, SwiftLint, the stored defaults check and shfmt) before you push, and `scripts/format.sh` to fix what the tools can fix; CI's fast checks run the lint again, so it must pass before a pull request is reviewed. `scripts/bootstrap.sh` installs the pinned SwiftLint and shfmt.

The findings already in the code when the shared rules were turned on are listed in [`.swiftlint-baseline.json`](.swiftlint-baseline.json), so they don't fail the check while they are fixed. The list only shrinks: a change that fixes a finding first makes `scripts/lint.sh` pass, then regenerates the list with `swiftlint lint --write-baseline .swiftlint-baseline.json`, and its diff removes entries and adds none. One thing else may change: a file already listed for its length or its type's length is listed with its count of lines, so a change that adds lines to it updates that count.

Public symbols are documented in DocC. A change to the public API updates its article in the same pull request.

New source files that Waypoint owns start with this header:

```swift
//
//  FileName.swift
//  Waypoint
//
//  Created by <your name> <<your email>>.
//  Copyright © <year> <your name>. MIT License.
//
```

[`.gitar/rules/file-headers.md`](.gitar/rules/file-headers.md) gives the same lines for `.sh` and `.py` files, and says why a shared file's header is not checked.

## Pull requests

- **One issue per pull request.** Put one `Closes #<issue>` line in the body, or the full `owner/repo#<issue>` reference when the issue lives in another repo. Don't copy the issue's labels: the issue carries them, and the pull request takes only its type label, which a workflow sets (a maintainer sets it on a pull request from a fork, which the workflow skips), and the labels the review flow asks for, such as `review-when-green` (below). The labels are the organization's shared set plus this repo's own, listed in [`.github/labels.toml`](.github/labels.toml) and [`.github/labels-own.toml`](.github/labels-own.toml); the Labels workflow ([`labels.yml`](.github/workflows/labels.yml)) makes GitHub match the two files, so a label changes in a pull request, never by hand. A pull request that is one step of a larger issue uses `Part of` lines instead.
- **Title:** one plain English sentence in the imperative that says what the change does for the package, with no prefix and no trailing period. For example: "Refuse a push when the route has no destination". Dependabot's own pull requests keep the titles it writes; CodeRabbit's title check passes them ([`.coderabbit/pre-merge-checks/pr-title.md`](.coderabbit/pre-merge-checks/pr-title.md)).
- **Body:** fill in every section of the [template](.github/pull_request_template.md). Flag any public API change. The required **Pull request rules** check ([`scripts/check-pr-rules.py`](scripts/check-pr-rules.py)) holds the merge until the title, the body and the branch meet the rules it lists, and reruns when the title or the body is edited. CodeRabbit's pre-merge checks explain a failure in words; the breaking change, public symbols, tests and UI tests checks hold its approval, and the rest warn. They are in [`.coderabbit/pre-merge-checks/`](.coderabbit/pre-merge-checks/), one file each.
- **Changelog:** add an entry file to [`changelog/`](changelog/README.md) for anything a package user would notice, so two pull requests never change the same lines. A release joins the files into `CHANGELOG.md`. When an entry is required, and when it can be skipped, is the "Docs and CHANGELOG" section of the [pull request template](.github/pull_request_template.md).
- **Commits tell the story.** Each commit says what it changes and why. A review fix is a new commit that says what it fixes and why, never a `fixup!`, `squash!` or `amend!` commit, "WIP" or "Address review"; **Pull request rules** fails those.
- **Never merge `main` into the branch.** The pull request merges as it is, and **Pull request rules** fails a branch holding a merge commit. "Protect main" doesn't require an up-to-date branch, and the checks on `main` run again after every merge.

## Review and merge

- A pull request merges when its review is clean and every check is green.
- **Open it as a draft with the `review-when-green` label.** The **Review gate** ([`review-gate.yml`](.github/workflows/review-gate.yml), the organization's shared [`scripts/review-gate.sh`](scripts/review-gate.sh), whose header says how it works) keeps it a draft until the checks [`.github/review-gate.toml`](.github/review-gate.toml) lists pass on its head. Then it waits in line, since CodeRabbit's free plan reviews about one commit an hour here: the **Review turns** workflow ([`review-turns.yml`](.github/workflows/review-turns.yml), the shared [`scripts/review-turns.py`](scripts/review-turns.py), whose header holds the order) marks the next one in line ready when a review is free, and both CodeRabbit and Gitar review it from there, since both skip drafts. Put the label on once, when the work is finished, and leave it on until the merge. A push to a ready pull request turns it back into a draft until that push passes too, but Gitar reviews a push that lands while the pull request is ready before the gate can turn it into a draft, so before pushing a fix, turn it into a draft yourself and check it carries `review-when-green`, which the gate needs to mark it ready again. Drafts run every check, so the bots never review a head that doesn't lint or build. The gate acts only on pull requests from branches in this repository: a pull request from a fork is marked ready by its author.
- **Auto-merge** ([`auto-merge.yml`](.github/workflows/auto-merge.yml), the shared [`scripts/auto-merge.sh`](scripts/auto-merge.sh)) turns GitHub's auto-merge on, for the pull requests that script takes, once both CodeRabbit and Gitar approved the head commit, with the exceptions the header of [`scripts/check-reviewer-approvals.py`](scripts/check-reviewer-approvals.py) holds, for a Dependabot pull request and for a month Gitar is over its limit, and off when they haven't; when the approvals can't be read, its run fails and leaves auto-merge as it was. A `hold` label keeps it off, though one added while the script adds a pull request that can already merge to the merge queue may come too late to stop that; closing the pull request is the stop GitHub enforces. A pull request that conflicts with `main` carries the `conflict` label until it merges cleanly again; the Mark conflicts workflow ([`mark-conflicts.yml`](.github/workflows/mark-conflicts.yml)) sets it and takes it off, so nobody adds it by hand. Auto-merge also puts a pull request back into the merge queue when its queue run failed only because GitHub had no Mac for a job. A draft isn't one: the Review gate marks a draft with `review-when-green` ready again once its checks pass, and a gate run already under way can do so even after the label comes off. A pull request from a fork is merged by a maintainer. Main merges only through its merge queue, which squashes each pull request into one commit: the queue tests it once more on top of the latest `main`, and its required **Reviewer approvals** check reads the pull request's own reviews, so nothing merges until both bots approved its head, with the two exceptions above ([TESTING.md: On pull requests (CI)](TESTING.md#on-pull-requests-ci) says what the queue runs). **Reviewer approvals so far** only shows where the approvals stand before the queue, as one status on the head commit of a pull request from this repository; a fork's gets none, and a maintainer merges it with the admin bypass. The **Pull request type label** workflow ([`pr-type-label.yml`](.github/workflows/pr-type-label.yml)) sets the type label a title's purpose names, such as `fix` for "[Fix] Stop the clock hop", and where the title names none, as here with `title_purpose` off in [`.github/pr-rules.toml`](.github/pr-rules.toml), the type its branch names, such as `fix` for `fix/31-sheet-dismiss-crash`. A branch type that is no label, such as `spike`, leaves the labels as they are.
- **CodeRabbit** reviews every pull request that is ready for review but Dependabot's, which its free plan skips (the Auto-merge item above says what those need), against the organization's shared rules, Waypoint's own rules in [`.coderabbit/instructions/`](.coderabbit/instructions/) and [TESTING.md](TESTING.md), with only blockers and should-fix items as inline comments; a broken style rule is a should-fix item. Fix or answer each one. A thread below major severity that is still open doesn't hold the merge: a daily job in the engineering-standards repository files what a merged pull request left open as an issue, to fix later. It approves the pull request once no finding of major severity is open and none of its error-mode checks fails (breaking change recorded, public symbols documented, tests pin promises, UI changes come with UI tests), and `main` needs that approval to merge; a pull request whose review was rate limited or skipped waits for a review. Its settings, and why each is set, are in [`.coderabbit.yaml`](.coderabbit.yaml), what it looks for in each kind of file in [`.coderabbit/instructions/`](.coderabbit/instructions/), and its checks in [`.coderabbit/pre-merge-checks/`](.coderabbit/pre-merge-checks/).
- **Gitar** reviews a pull request once it is ready for review, as the Review gate above says, on a trial, aimed at logic, behaviour and security rather than style, by the rules in [`.gitar/review/review.md`](.gitar/review/review.md) and its checks in [`.gitar/rules/`](.gitar/rules/) (file headers, Swift 6 concurrency, breaking changes, UI tests that drive the screen, the example app first). A finding of important severity or higher requests changes and holds the merge until a push fixes it; it never writes commits or edits the description. Its findings are inline review threads, so fix or answer each one as you would CodeRabbit's; Gitar resolves its own thread once a push fixes it.
- **SonarQube Cloud** analyzes a pull request when the checks workflow runs [`scripts/sonar-scan.sh`](scripts/sonar-scan.sh), as one of the checks' stages ([TESTING.md: On pull requests (CI)](TESTING.md#on-pull-requests-ci)), and its quality gate is a required check (bugs, security, code quality and duplication on new code). [`sonar-project.properties`](sonar-project.properties) names the organization, the project, the source and test folders and the source encoding; the rules, the gate and the server-side settings come from the organization's shared settings in engineering-standards.
- **Codecov** reports `WaypointCore`'s coverage, once the checks workflow uploads it, as two statuses, the whole project and the changed lines, with no comment on the pull request. Its settings are in [`codecov.yml`](codecov.yml).
- **A squash merge for every pull request** (Yousef, 2026-12-07), titled with the pull request title followed by `(#<number>)`, as Auto-merge makes it. Never a rebase merge.
- Pull requests merge one at a time, once the [merge gate](TESTING.md#2-which-run-is-needed) passes. No Mac run gates a merge; what the Mac still runs is in [TESTING.md: Which run is needed](TESTING.md#2-which-run-is-needed).
- The branch is deleted after the merge. A branch under a tool's prefix (`claude/`, `codex/` or `copilot/`) can't be created: the repository's "Block tool branch names" ruleset refuses it, so no such branch is left to clean up.

## License

By contributing, you agree that your contributions are licensed under the [MIT license](LICENSE).
