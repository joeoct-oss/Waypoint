---
title: "New source files carry the author header"
description: "Every new Swift, shell or Python file opens with the package's file header"
type: check
when: "Every pull request: the header part applies to added or renamed .swift, .sh and .py files, the attribution part to every added line and commit message"
actions: "Mark the check unmet and name each file whose header is missing or wrong"
---

# New source files carry the author header

Every added or renamed `.swift` file opens with the seven-line header in `CONTRIBUTING.md`, which
is the home of its format: the file's own name, Waypoint (or the example app's target name in
`Example/`, such as `WaypointExample`), and the author's name, email and the MIT copyright line
with the year the file was created. A `.sh` or `.py` file has the same lines as `#` comments,
after its `#!/usr/bin/env` line. A shared file, whose header or docstring says "This is a shared
file", such as `scripts/fix-swift-style.py` or `scripts/lint.sh`, is an unchanged copy of one of
the organization's shared files, so its header names that file's home and is not checked.

The check is met when each such file has the header, with the right file name and a person as
its author. It fails when the header is missing or names the wrong file, or when any added line
in the PR (a file, a comment or a commit message) holds AI or tool attribution: a
`Co-Authored-By` trailer naming an AI tool, a `Claude-Session` line, "Generated", "Written",
"Created" or "Made" with, by or using an AI tool's name, any link to a page on the claude.ai
site, or the hidden project credit comment. Source fixtures inside string literals in tests are
not files and need no header.
