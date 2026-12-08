---
id: swift-tests
paths:
  - "Tests/**/*.swift"
  - "Example/ModuleTests/**/*.swift"
  - "Example/WaypointExampleTests/**/*.swift"
---

# Tests

The shared Swift testing rules come from the organization's code guidelines. Report each broken
rule as an inline should-fix finding (major severity), never as a nitpick. A test reaches the code
through the public API, the way an app does.

Waypoint's own rules:

- Unit tests use Swift Testing only; XCUITest is for the UI tests in
  `Example/WaypointExampleUITests/`, which have no display names, so their method names are the
  only name. `TESTING.md` is the home of how tests run.
- Each test pins one promise the code makes to its user: flag an added `@testable` import,
  checks on private state, internal order, counts or timing, a sleep that waits for an event, and
  a test that repeats another test's promise. An `@testable` import already in a file may stay
  until that file's tests are rewritten, so don't flag one the pull request only keeps. Wait for a router change with the test support's
  `until(_:)`, never a sleep.
- Test doubles come from Understudy, picked by each test for itself. A test collects calls with a
  `Spy` (read back with `calls`) and acts once with `Once`, instead of a captured `var`.
- The compile fixtures in `Tests/CompileFailures/` and `Tests/CompileSuccesses/` pin what compiles
  and what doesn't: flag a changed public API whose compile promise no fixture pins.
- Not flagged: a test that checks a spy's calls when the call is an effect the user relies on.
