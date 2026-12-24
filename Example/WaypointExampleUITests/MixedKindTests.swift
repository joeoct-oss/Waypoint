//
//  MixedKindTests.swift
//  WaypointExampleUITests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import XCTest

// UIKit and SwiftUI screens in one journey, and the Lab's popover and dialogs, in the running app.
@MainActor
final class MixedKindTests: XCTestCase {
    private static let lampOnly = [
        1
    ]
    private static let orderPlaced = "Order 1042 placed"
    private static let cancelled = "Checkout was cancelled"

    // MX-01: a UIKit list pushes a SwiftUI product, and Back goes to the list.
    func testSwiftUIProductOpensFromAUIKitList() {
        let app = ExampleApp.launch(labExample: .swiftUIInUIKit)
        app.cells[Identifiers.uiKitListRow].firstMatch.tapWhenReady()

        let product = app.descendants(matching: .any)[Identifiers.hostedProduct]
        XCTAssertTrue(product.waitForExistence(timeout: UITestSteps.timeout))

        app.navigationBars.buttons["Shop"].firstMatch.tapWhenReady()
        XCTAssertTrue(app.tables[Identifiers.uiKitList].waitForExistence(timeout: UITestSteps.timeout))
        XCTAssertTrue(product.waitForNonExistence(timeout: UITestSteps.timeout))
    }

    // MX-02: the size guide is a UIKit screen over a SwiftUI product, and Done goes back to it.
    func testSizeGuideOpensOverAProduct() {
        let app = ExampleApp.launch(shopPath: Self.lampOnly)
        let button = app.buttons[Identifiers.productSizeGuide]
        XCTAssertTrue(app.reveal(button), "missing \(Identifiers.productSizeGuide)")
        button.tapWhenReady()

        let sizes = app.tables[Identifiers.sizeGuide]
        XCTAssertTrue(sizes.waitForExistence(timeout: UITestSteps.timeout))
        app.buttons[Identifiers.sizeGuideDone].tapWhenReady()

        XCTAssertTrue(sizes.waitForNonExistence(timeout: UITestSteps.timeout))
        XCTAssertTrue(app.buttons[Identifiers.addToCart].waitForExistence(timeout: UITestSteps.timeout))
    }

    // MX-03: an older UIKit screen starts the checkout and shows the order it returned.
    func testUIKitScreenGetsTheOrder() {
        let app = ExampleApp.launch(labExample: .existingScreen)
        app.buttons[Identifiers.basketCheckout].tapWhenReady()
        app.buttons[Identifiers.hostedContinue].tapWhenReady()
        app.buttons[Identifiers.hostedPlace].tapWhenReady()

        XCTAssertTrue(app.staticTexts[Self.orderPlaced].waitForExistence(timeout: UITestSteps.timeout))
    }

    // MX-03: a checkout the reader closes gives the screen no order.
    func testUIKitScreenHearsOfACancelledCheckout() {
        let app = ExampleApp.launch(labExample: .existingScreen)
        app.buttons[Identifiers.basketCheckout].tapWhenReady()
        let next = app.buttons[Identifiers.hostedContinue]
        XCTAssertTrue(next.waitForExistence(timeout: UITestSteps.timeout))
        app.navigationBars["Checkout"].buttons[Identifiers.labDemoClose].firstMatch.tapWhenReady()

        XCTAssertTrue(app.staticTexts[Self.cancelled].waitForExistence(timeout: UITestSteps.timeout))
    }

    // SH-09: on a narrow window the popover's content is a sheet, and Done closes it.
    func testPopoverOpensAndCloses() {
        let app = ExampleApp.launch(labExample: .popover)
        app.buttons[Identifiers.popoverOpen].tapWhenReady()

        let done = app.buttons[Identifiers.popoverContent]
        done.tapWhenReady()

        XCTAssertTrue(done.waitForNonExistence(timeout: UITestSteps.timeout))
    }

    // AL-01: the demo asks before it removes, and says what the reader answered.
    func testConfirmAsksFirst() {
        let app = ExampleApp.launch(labExample: .confirm)
        app.buttons[Identifiers.dialogAsk].tapWhenReady()
        app.alerts.buttons["Remove"].tapWhenReady()

        let answer = app.descendants(matching: .any)[Identifiers.dialogResult]
        XCTAssertTrue(answer.waitForExistence(timeout: UITestSteps.timeout))
    }
}
