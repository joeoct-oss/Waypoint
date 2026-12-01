---
title: "UI tests drive the screen as a person does"
description: "A UI test reaches the app only through the screen and waits on elements, never on time"
type: check
when: "PRs that change files under Example/WaypointExampleUITests/"
actions: "Mark the check unmet and name each test and line that breaks it"
---

# UI tests drive the screen as a person does

`TESTING.md` is the home of these rules: a UI test covers a real interaction and checks what a
person sees, its waits follow `TESTING.md`'s wait guidance, and the quarantine follows "Flaky
tests and quarantine".

The check is met when no added or changed UI test reads app state any way other than through the
screen, finds an element by index or position instead of its accessibility identifier, or waits
with a fixed sleep (`sleep`, `usleep`, `Thread.sleep`, `Task.sleep`) instead of on an element.
