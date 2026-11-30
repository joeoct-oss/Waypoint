---
title: "UI tests drive the screen as a person does"
description: "A UI test reaches the app only through the screen and waits on elements, never on time"
type: check
when: "PRs that change files under Example/WaypointExampleUITests/"
actions: "Mark the check unmet and name each test and line that breaks it"
---

# UI tests drive the screen as a person does

`TESTING.md` is the home of this rule.

The check is met when every added or changed UI test keeps all of these:

- It reaches the app the way a person does: taps, swipes, typing and system links, and reads
  only what the screen shows.
- It finds elements by accessibility identifier, never by index or position.
- It waits on an element with a timeout, never a fixed sleep (`sleep`, `usleep`,
  `Thread.sleep`, `Task.sleep`).
- A quarantined test (`Example/quarantine.json`) has an issue link, and the list holds at most 3.
