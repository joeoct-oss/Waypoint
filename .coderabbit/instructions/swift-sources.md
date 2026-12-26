---
id: swift-sources
paths:
  - "Sources/**/*.swift"
---

# Package sources

The shared Swift software and clean code rules come from the organization's code guidelines.
Report each broken rule as an inline should-fix finding (major severity), never as a nitpick.

Waypoint's own rules:

- Code builds in the Swift 6 language mode with strict concurrency, with Swift 6.2 through the
  newest release, on iOS 17 and macOS 14. Flag an API newer than the platform floor in
  `Package.swift` without an availability check.
- `Sources/WaypointCore` also builds and tests on Linux, so it imports only the modules
  `scripts/check-core-imports.sh` allows: flag SwiftUI, UIKit or any other import there.
  The main actor is the core's only writer, so it takes no lock or queue.
- Navigation state is main actor state: flag a router, coordinator or flow member that changes it
  off the main actor, and a change to the order in which navigation is delivered or cancelled
  that no test pins.
- Flag `@unchecked Sendable` or `nonisolated(unsafe)` without a comment naming what guards the
  state, `@preconcurrency` on a conformance, a mutable global or `static var`, an unstructured
  `Task` where `async let`, a task group or the caller's own task would do, a semaphore or other
  blocking wait on async work, and a `Task` in `deinit` that captures `self`. Raise a
  concurrency issue only with a realistic sequence that triggers it.
- A public API change shows its use in the example app (`Example/`) in the same pull request;
  flag a new or changed public API that no example code uses, and example code that still uses a
  removed or renamed form.
- A value type changes through a named function that checks the change: `with…` for one field
  (`options.withDetents(...)`), an `-ing` verb for an operation
  (`registry.registering(ProductRoute.self)`), or a reducer.
- Objects that own state over time (routers, the tree, a transaction) keep as few stored `var`s
  as they need, changed only by named functions in their own file that check the change. A
  setting changes through a guarded function, such as
  `router.setFallback(.popToRoot, for: .routeNotInPath)`, which reports `invalidSetting` and keeps
  the old value when the new one breaks a rule: flag a public settable property.
- Code that parses a deep link or system link URL is a trust boundary: flag input it uses
  without checking.
- Flag a breaking change to public API (removed, renamed, relabelled or retyped declaration,
  changed generic constraints, dropped `Sendable`, changed default argument, new protocol
  requirement without a default, new public enum case, changed isolation of a public async
  function) that neither an entry file in `changelog/` nor `CHANGELOG.md`
  records as breaking.
