---
id: ui-tests
paths:
  - "Example/WaypointExampleUITests/**"
---

# UI tests

XCUITest UI tests of the example app. Report each broken rule as an inline should-fix finding
(major severity), never as a nitpick.

- A UI test drives the screen as a person does: taps, swipes, typing and system links. Flag a
  test that reads app state any way other than through the screen.
- Flag a fixed sleep or a wait without a timeout: wait on the element.
- Flag a query by index or by position instead of an accessibility identifier.
