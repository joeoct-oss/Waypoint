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

- An added or renamed file opens with the seven-line file header: `//`, the file's own name,
  Waypoint (or the example app's target name in `Example/`), `//`, "Created by Yousef Mohamed
  <youseef.elserwey@gmail.com>.", "Copyright © <year> Yousef Mohamed. MIT License." and `//`.
  Source fixtures in test string literals are not files.
- `CODE_STYLE.md`'s rules apply to sources, tests, DocC snippets and the example app alike, since
  readers copy all of them.
