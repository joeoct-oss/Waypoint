---
title: "Public API shows its use in the example app"
description: "Every public API change ships with its use in Orbit Shop, the example app"
type: check
when: "PRs that add or change public or open declarations under Sources/"
actions: "Mark the check unmet and name each public API the example app doesn't use or still uses the old way"
---

# Public API shows its use in the example app

The example app in `Example/` is the first app every feature is built in, end to end, before any
other app uses it.

The check is met when every public API the PR adds or changes is used in the example app in the
same PR, the way an app would use it, and no example code still uses a form the PR removes or
renames. A change that only adds a doc comment, or an internal change with no public effect,
passes.
