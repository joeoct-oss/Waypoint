//
//  AccessibilityTests.swift
//  WaypointExampleUITests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import XCTest

// The main screens with the system's accessibility audit, at the largest text size, and from right
// to left.
@MainActor
final class AccessibilityTests: XCTestCase {
    private static let lampOnly = [
        1
    ]
    private static let lamp = "Orbit Lamp"
    // What a screen reader and a large text size need. Contrast is the design system's own check.
    private static let audited: XCUIAccessibilityAuditType = [
        .elementDetection,
        .sufficientElementDescription,
        .trait,
    ]
    private static let largestText = [
        "-UIPreferredContentSizeCategoryName",
        "UICTContentSizeCategoryAccessibilityXXXL",
    ]
    private static let rightToLeft = [
        "-AppleTextDirection",
        "YES",
        "-NSForceRightToLeftWritingDirection",
        "YES",
    ]

    func testShopPassesTheAudit() throws {
        let app = ExampleApp.launch()
        XCTAssertTrue(app.waitForTabBar(shown: true))

        try app.performAccessibilityAudit(for: Self.audited)
    }

    func testProductPassesTheAudit() throws {
        let app = ExampleApp.launch(shopPath: Self.lampOnly)
        XCTAssertTrue(app.buttons[Identifiers.addToCart].waitForExistence(timeout: UITestSteps.timeout))

        try app.performAccessibilityAudit(for: Self.audited)
    }

    func testCartPassesTheAudit() throws {
        let app = ExampleApp.launch(shopPath: Self.lampOnly)
        app.buttons[Identifiers.addToCart].tapWhenReady()
        XCTAssertTrue(app.buttons[Identifiers.checkout].waitForExistence(timeout: UITestSteps.timeout))

        try app.performAccessibilityAudit(for: Self.audited)
    }

    // AX-03: at the largest text a product still opens and can be bought.
    func testLargestTextStillShops() {
        let app = ExampleApp.launch(systemArguments: Self.largestText)
        let lamp = app.buttons[Identifiers.product(id: 1)]
        XCTAssertTrue(app.reveal(lamp), "missing \(Self.lamp)")
        lamp.tapWhenReady()
        app.buttons[Identifiers.addToCart].tapWhenReady()

        XCTAssertTrue(app.buttons[Identifiers.checkout].waitForExistence(timeout: UITestSteps.timeout))
    }

    // AX-05: from right to left, Back sits on the right and goes back to Shop.
    func testBackIsOnTheRightFromRightToLeft() {
        let app = ExampleApp.launch(
            shopPath: Self.lampOnly,
            systemArguments: Self.rightToLeft
        )
        let bar = app.navigationBars[Self.lamp]
        XCTAssertTrue(bar.waitForExistence(timeout: UITestSteps.timeout))
        let back = bar.buttons["Shop"].firstMatch
        XCTAssertTrue(back.waitForExistence(timeout: UITestSteps.timeout))
        XCTAssertGreaterThan(back.frame.midX, app.frame.midX)

        back.tapWhenReady()

        XCTAssertTrue(app.waitForTabBar(shown: true), "Back didn't land on Shop")
    }
}
