---
id: swift-style
paths:
  - "**/*.swift"
---

# Swift code style

The shared Swift style rules come from the organization's code guidelines. Report each broken
rule as an inline should-fix finding (major severity) that names the rule, never as a nitpick.
CI's fast checks run swift-format and SwiftLint (`scripts/lint.sh`), which catch most of them;
review catches what they miss. Apply a rule only to the lines the pull request adds or changes.

Waypoint's own rules:

- An added or renamed file opens with the seven-line file header in `CONTRIBUTING.md`, with the
  file's own name, Waypoint (or the example app's target name in `Example/`) and its author.
  Source fixtures in test string literals are not files.
- Names in coordination code: a function that builds a flow is `make…Flow()`, such as
  `makeLoginFlow()` or `makeTabFlow(for:)`, and one that navigates is `show…()`, such as
  `showProduct(id:)`, the same in SwiftUI and UIKit; root coordinators implement
  `makeFlow(for:)`. A closure argument in a coordinator calls one of these named functions
  instead of navigating inline.
- A conformance comment may name Waypoint's shared sets with one reason: `NavigationValue`,
  `NavigationRecord` and `NavigationStateValue` for Waypoint's own value types, and `Route`,
  `NavigationTab` and `NavigationRoot` for an app's types. Flag a new set named for fewer than
  three types or three conformances.
