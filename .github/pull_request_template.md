<!--
Fill in every section. The required "Pull request rules" check holds the merge while a section
is missing, while "What changed and why" or "Tests" still holds only this template's text, or
while a commit doesn't say why (see "Commits"). Write "not needed, because ..." instead of
deleting a section or a line. The comments can stay; they don't show on the page.
-->

Closes <owner/repo>#<issue>
<!-- One issue per pull request: one "Closes" line, plus a "Part of <owner/repo>#<n>" line for
each larger issue this is a step of. A step of a larger issue may have only "Part of" lines. -->

**Plan:** a link to the plan, or "not needed"

## What changed and why

<!-- Each change and the reason for it, so the diff needs no guessing. Flag any public API
change, and say whether it is breaking. -->

## Commits

<!-- The commit rules are in CONTRIBUTING's "Pull requests" section, and the Pull request rules
check (scripts/check-pr-rules.py, .github/pr-rules.toml) holds them. -->

- [ ] Each commit says what it changes and why, and the branch holds no merge commit

## Tests

<!-- The promise each new or changed test pins, by its display name, or why no test is
needed. -->

- [ ] Each new or changed test names the promise it pins and reaches the code only the way its user does: no new `@testable`, private state, internal counts or sleeps
- [ ] The tests were written first and failed before the change, or no test is needed (say why above)
- [ ] UI tests added or updated for visible behaviour, or not needed, because ...
- [ ] The merge gate in [TESTING.md](https://github.com/joeoct-oss/Waypoint/blob/main/TESTING.md#2-which-run-is-needed) passed

## Docs and CHANGELOG

- [ ] Changelog entry added as `changelog/<issue>-<words>.md` or, in a release pull request, those files joined into `CHANGELOG.md` with `scripts/join-changelog.py`, or no entry because ... (only when `CHANGELOG.md`, `Sources/` and `Package.swift` are all unchanged)
- [ ] Every doc that states what this changes is updated in this pull request, or none does
- [ ] Every new public symbol has a doc comment

## Checklist

- [ ] Code follows the organization's shared rules and Waypoint's own in `.coderabbit/instructions/`
- [ ] No tool or AI attribution in this body, the commits or the files
- [ ] `scripts/lint.sh` passes (swift-format, SwiftLint, the stored defaults check and shfmt; CI's fast checks run it too); required before review
