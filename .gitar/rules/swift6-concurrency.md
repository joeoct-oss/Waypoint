---
title: "Swift 6 concurrency stays checked"
description: "No escape hatch from strict concurrency without a written reason"
type: check
when: "PRs that change Swift files under Sources/ or Example/"
actions: "Mark the check unmet and name each declaration that breaks it"
---

# Swift 6 concurrency stays checked

The package builds in the Swift 6 language mode with strict concurrency, from Swift 6.2 to the
newest release, on iOS 17 and macOS 14, and `WaypointCore` also on Linux. This check is the home
of the rule that the package writes every isolation, since a library can't rely on its clients'
defaults; `.coderabbit/instructions/example-app.md` holds the example app's isolation, and
`scripts/check-concurrency.sh` checks what a pattern can.

The check is met when the changed code keeps all of these:

- No `@unchecked Sendable`, `nonisolated(unsafe)`, `@preconcurrency`, `assumeIsolated`,
  `unsafeBitCast` or other unsafe escape under `Sources/`, unless the line above it is a
  `// concurrency-escape: <reason> (<link>)` comment and `scripts/check-concurrency.sh` lists it.
- `Sources/WaypointCore` takes no lock or queue (`NSLock`, `Mutex`, `DispatchQueue`,
  `Task.detached`): the main actor is the core's only writer.
- The package writes every isolation; navigation state changes on the main actor. The example
  app is main actor by default, so it writes no `@MainActor` and marks only what runs elsewhere.
- No mutable global or `static var`.
- No unstructured `Task` where `async let`, a task group or the caller's own task would do, no
  semaphore or other blocking wait on async work, and no `Task` in `deinit` that captures `self`.
- No syntax or library API newer than Swift 6.2 unless it is behind `#if compiler(>=6.x)`, and
  no API newer than iOS 17 or macOS 14 without an availability check.

Raise a data race only with a realistic sequence of calls that triggers it. Don't count: missing
`Sendable` on an actor, a `sending` parameter, or `nonisolated` on a member that reads only `let`
state.
