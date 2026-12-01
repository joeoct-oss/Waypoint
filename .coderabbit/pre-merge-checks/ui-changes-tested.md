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
Sources/WaypointUIKit/ or Example/ outside the test folders. Otherwise fail when it changes what a person sees or does on a
screen (a screen shown, presented, pushed or dismissed, a sheet's or tab's behaviour, a deep or
system link's result, a control's label or identifier) and no UI test in
Example/WaypointExampleUITests/ is added or updated to pin it, unless the description says why no
UI test is needed, such as a refactor that keeps every screen the same. A UI test drives the
screen as a person does and waits on elements, never sleeps. Name each visible change that has no
UI test.
