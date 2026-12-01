# How to review a Waypoint pull request

Gitar reviews beside CodeRabbit and gates the merge: the required "Reviewer approvals" check
needs Gitar's approval of the head commit, any finding of important severity or higher requests
changes, which holds the pull request, and `main` needs every review thread resolved.
Gitar never writes commits and never edits the pull request description. So rate a finding
important only when it is a blocker or a should-fix item below. Waypoint runs inside apps that
navigate with it, so a change reaches every screen they show.

The organization's review instructions and shared rules come from Gitar's configuration
repository. On top of them, for Waypoint:

- Look hardest at the order in which a router, coordinator or flow delivers and cancels
  navigation, main-actor navigation state, deep link and system link parsing, and breaking public
  API changes: logic and behaviour bugs the linters and SonarQube Cloud can't see, races, and
  tests that would pass with the bug.
- The checks in `.gitar/rules/` (file headers, Swift 6 concurrency, breaking changes, UI tests
  that drive the screen, and the example app first) are reported under Verification.
  Verification alone doesn't block a merge, so a diff line that breaks one of those rules is also
  a should-fix finding.
- Waypoint's own style rules are in `.coderabbit/instructions/`, and CodeRabbit owns them.

@CODE_STYLE.md

@TESTING.md
