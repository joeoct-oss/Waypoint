//
//  SheetDrag.swift
//  WaypointExampleUITests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import XCTest

// Drags a sheet between its sizes by its grabber. On iOS 27.2 one `swipeUp()` on the sheet's
// navigation bar often leaves the sheet at medium, since the bar takes the swipe.
extension XCUIElement {
    // The drag starts this far above the sheet's navigation bar, on its grabber, and ends at this
    // share of the screen's height.
    private static let grabberOffset: CGFloat = -12
    private static let dragEndShare: CGFloat = 0.08
    private static let dragPress: TimeInterval = 0.1

    // Drags up, once, the sheet this navigation bar belongs to. The sheet can still settle back,
    // so the caller checks its size and drags again.
    @MainActor
    func dragSheetUp(in app: XCUIApplication) {
        let grabber = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0))
            .withOffset(CGVector(dx: 0, dy: Self.grabberOffset))
        let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: Self.dragEndShare))
        grabber.press(forDuration: Self.dragPress, thenDragTo: top)
    }
}
