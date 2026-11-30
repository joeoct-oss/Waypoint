---
id: shell
paths:
  - "**/*.sh"
---

# Shell scripts

The shared shell rules come from the organization's code guidelines. Report each broken rule as an
inline should-fix finding (major severity), and post every ShellCheck finding of warning or error
level inline.

Waypoint's own rules:

- Scripts run on Linux CI, and the ones a contributor runs also run on a Mac, so they use no
  GNU-only or BSD-only flags.
- The file header names the file, Waypoint, "Created by Yousef Mohamed" and the MIT copyright
  line.
- Flag a change that lets a failing test pass: `scripts/judge-test-results.sh` and
  `scripts/flaky-tests.py` decide when a failed test blocks, by the flaky test rules in
  `TESTING.md`.
