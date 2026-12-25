---
id: ui-changes-tested
name: "UI changes come with UI tests"
mode: error
report: coderabbit
paths:
  - "Sources/WaypointCore/**"
  - "Sources/Waypoint/**"
  - "Sources/WaypointUIKit/**"
  - "Example/**"
---

# UI changes come with UI tests

Pass if the pull request changes no file under Sources/WaypointCore/, Sources/Waypoint/,
Sources/WaypointUIKit/ or Example/ outside the test folders. Otherwise read which changes to what a
person sees or does on a screen the description names (a screen shown, presented, pushed or
dismissed, a sheet's or tab's behaviour, a deep or system link's result, a control's label or
identifier). Fail when any one of them has no UI test in Example/WaypointExampleUITests/ added or
updated to pin it, unless the description says why that change needs none, such as a refactor that
keeps every screen the same. Also fail for each screen the pull request plainly changes that the
description doesn't name and gives no such reason for. A UI test drives the screen as a person does
and waits on elements, never sleeps; one test may pin several of the changes.

Name every named change that has no UI test in the first review, all at once. Don't fail for a
state, a size, a combination or a small visual detail that the description doesn't name, and don't
ask for a further case of a change that a UI test already pins: put it in a minor note instead.
