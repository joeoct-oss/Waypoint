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
identifier). Fail when no UI test in Example/WaypointExampleUITests/ is added or updated to pin one
of them, unless the description says why no UI test is needed, such as a refactor that keeps every
screen the same. Also fail when the pull request plainly changes a screen and the description names
no such change and gives no such reason. A UI test drives the screen as a person does and waits on
elements, never sleeps; one test may pin several of the changes.

Name every named change that has no UI test in the first review, all at once. Don't fail for a
state, a size, a combination or a small visual detail that the description doesn't name, and don't
ask for a further case of a change that a UI test already pins: put it in a minor note instead.
