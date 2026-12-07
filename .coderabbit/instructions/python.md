---
id: python
paths:
  - "**/*.py"
---

# Python scripts

The shared Python rules come from the organization's code guidelines. Report each broken rule as
an inline should-fix finding (major severity), never as a nitpick. Ruff runs in CI's fast checks
with `ruff.toml`.

Waypoint's own rules:

- Scripts use only the standard library and run with `python3 -I` on the CI runner's Python.
- The file header names the file, Waypoint, "Created by Yousef Mohamed" and the MIT copyright
  line. The exception is a shared file, whose header or docstring says "This is a shared file":
  an unchanged copy of one of the organization's shared scripts, such as scripts/fix-swift-style.py, whose header
  names its shared home and is not checked.
- Comment and docstring lines end by column 100, code lines by 120.
- A script with rules carries a `--self-check` that `scripts/test-linux.sh` runs with the script
  checks; flag a changed rule that no self-check case pins.
