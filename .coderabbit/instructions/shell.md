---
id: shell
paths:
  - "**/*.sh"
---

# Shell scripts

The shared shell rules come from the organization's code guidelines. Report each broken rule as an
inline should-fix finding (major severity). ShellCheck runs in CI's fast checks on
every tracked `.sh` file.

Waypoint's own rules:

- Scripts run on Linux CI, and the ones a contributor runs also run on a Mac, so they use no
  GNU-only or BSD-only flags.
- The file header names the file, Waypoint, "Created by Yousef Mohamed" and the MIT copyright
  line. The exception is a shared file, whose header or docstring says "This is a shared file":
  an unchanged copy of one of the organization's shared scripts, such as scripts/lint.sh, whose header
  names its shared home and is not checked.
- Flag a change that lets a failing test pass: `scripts/judge-test-results.sh` and
  `scripts/flaky-tests.py` decide when a failed test blocks, by the flaky test rules in
  `TESTING.md`.
