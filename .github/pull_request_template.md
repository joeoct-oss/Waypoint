<!--
Fill in every section. The required "Pull request rules" check holds the merge while a section
is missing, while "What changed and why" or "Tests" still holds only this template's text, or
while a commit doesn't say why (see "Commits"). Write "not needed, because ..." instead of
deleting a section or a line. The comments can stay; they don't show on the page.
-->

Closes <owner/repo>#<issue>
<!-- One issue per pull request: one "Closes" line, plus a "Part of <owner/repo>#<n>" line for
each larger issue this is a step of. A step of a larger issue may have only "Part of" lines. -->

**Plan:** <link to the plan, or "not needed">

## What changed and why

<!-- Each change and the reason for it, so the diff needs no guessing. Flag any public API
change, and say whether it is breaking. -->

## Commits

<!-- Every pull request lands as a merge commit, so its commits become main's history. Each
commit says what it changes and why. A review fix is a new commit that says what it fixes and
why, never a "fixup!", "squash!" or "amend!" commit, "WIP" or "Address review". Never merge main
into the branch: the pull request merges as it is. -->

- [ ] Each commit says what it changes and why, and the branch holds no merge commit

## Tests

<!-- The promise each new or changed test pins, by its display name, or why no test is
needed. -->

- [ ] Each new or changed test names the promise it pins and reaches the code only the way its user does: no `@testable`, private state, internal counts or sleeps
- [ ] The tests were written first and failed before the change, or no test is needed (say why above)
- [ ] UI tests added or updated for visible behaviour, or not needed, because ...
- [ ] The merge gate in [TESTING.md](https://github.com/joeoct-oss/Waypoint/blob/main/TESTING.md#2-which-run-is-needed) passed: every required check green on the head commit, the Linux gate and the Apple platform checks included

## Docs and CHANGELOG

- [ ] `CHANGELOG.md` updated under **Unreleased** (a release PR moves those entries under its version), or no entry because ... (only when `CHANGELOG.md`, `Sources/` and `Package.swift` are all unchanged)
- [ ] Every doc that states what this changes is updated in this pull request, or none does
- [ ] Every new public symbol has a doc comment

## Checklist

- [ ] Code follows `CODE_STYLE.md`, including a reason for every protocol conformance
- [ ] No tool or AI attribution in this body, the commits or the files
- [ ] `scripts/lint.sh` passes (swift-format and SwiftLint; CI's fast checks run it too); required before review
- [ ] Labels copied from the issue (type, area, priority, test, runs)
