---
id: example-app
paths:
  - "Example/**"
---

# Example app (Orbit Shop)

The example app shows every feature of the package in use, as an app would use it. Report each
broken rule as an inline should-fix finding (major severity), never as a nitpick.

- A change to public API in `Sources/` shows its use in the example app in the same pull request;
  flag an example that still uses the old form.
- A coordinator file stays under 500 lines (`scripts/check-coordinator-size.sh`,
  `CODE_STYLE.md`).
- The example app and its unit tests are main actor by default: flag `@MainActor` written there,
  except `Task { @MainActor in … }` sent from nonisolated code
  (`scripts/check-example-isolation.sh`). The UI tests keep Swift's default isolation, so this
  rule skips them.
- A folder uses only the folders its future module may depend on, in the order
  `scripts/check-example-module-edges.sh` lists: flag a new use across that order.
- A file imports `Waypoint`, or `WaypointCore` alone when it draws nothing, never both
  (`scripts/check-single-import.sh`).
