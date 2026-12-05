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
- A coordinator file stays under 500 lines (`scripts/check-coordinator-size.sh`). A coordinator
  decides navigation; it doesn't build screens or carry services. Past the limit, a flow of its
  own becomes a child flow, and code moves only to where it belongs, such as a factory or a type
  of its own: flag code moved into an extension file only to pass the count.
- The example app and its unit tests are main actor by default: flag `@MainActor` written there,
  except `Task { @MainActor in … }` sent from nonisolated code
  (`scripts/check-example-isolation.sh`). The UI tests keep Swift's default isolation, so this
  rule skips them.
- Code there marks only what runs elsewhere: `nonisolated` for work that needs no actor (plain
  values a route holds or a log handler builds, the log handlers, the design tokens, and the
  `Catalog/` types the UI tests share), and `@concurrent` for slow async work. Flag a closure that
  UIKit or SwiftUI may call off the main actor, such as a dynamic `UIColor` provider or an
  attribute transformer, made in main-actor code: it is inferred main actor and traps at run time.
- A service gets a protocol only when it reaches outside the app (auth, a server, a catalog that
  will be fetched) or when a test needs to control it, and the protocol arrives in the change
  whose test first needs it. Values and state holders that only read and write the local store
  stay concrete. A feature's dependency struct lists its services as `any` protocols or concrete
  types, never as structs of closures.
- A folder uses only the folders its future module may depend on, in the order
  `scripts/check-example-module-edges.sh` lists: flag a new use across that order.
- A file imports `Waypoint`, or `WaypointCore` alone when it draws nothing, never both
  (`scripts/check-single-import.sh`).
