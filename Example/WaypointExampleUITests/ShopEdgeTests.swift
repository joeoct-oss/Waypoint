//
//  ShopEdgeTests.swift
//  WaypointExampleUITests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import XCTest

// The edges of the shop's journeys: what a screen says when it has nothing to show or something
// went wrong, and what it asks before the reader loses something.
final class ShopEdgeTests: XCTestCase {
    private static let shopTitle = "Shop"
    private static let cartTitle = "Cart"
    private static let accountTitle = "Account"
    private static let searchTitle = "Search"
    private static let lampID = 1
    private static let lampPath = [
        lampID
    ]
    private static let soldOutPath = [
        6
    ]
    private static let unknownWord = "teapot"
    private static let homeLabel = "Home"
    private static let newStreet = " North"

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    // MA-09: View order closes checkout and shows the order in Account, with Orders under it.
    @MainActor
    func testViewOrderOpensTheOrder() {
        let app = ExampleApp.launch(signedIn: true)
        addProduct(Self.lampID, in: app)
        app.buttons[Identifiers.checkout].tapWhenReady()
        app.buttons[Identifiers.continueToPayment].tapWhenReady()
        app.buttons[Identifiers.continueToReview].tapWhenReady()
        app.buttons[Identifiers.placeOrder].tapWhenReady()

        app.buttons[Identifiers.viewOrder].tapWhenReady()

        let timeline = app.descendants(matching: .any)[Identifiers.orderTimeline]
        XCTAssertTrue(timeline.waitForExistence(timeout: UITestSteps.timeout), "the order didn't open")
        app.goBack()
        XCTAssertTrue(app.navigationBars["Orders"].waitForExistence(timeout: UITestSteps.timeout))
    }

    // SH-10: Close at Payment asks first, and leaving keeps the cart.
    @MainActor
    func testLeavingCheckoutAsksAndKeepsTheCart() {
        let app = ExampleApp.launch(signedIn: true)
        addProduct(Self.lampID, in: app)
        app.buttons[Identifiers.checkout].tapWhenReady()
        app.buttons[Identifiers.continueToPayment].tapWhenReady()

        app.buttons[Identifiers.closeCheckout].tapWhenReady()
        app.buttons[Identifiers.leaveCheckout].firstMatch.tapWhenReady()

        XCTAssertTrue(app.buttons[Identifiers.checkout].waitForExistence(timeout: UITestSteps.timeout))
        XCTAssertTrue(app.buttons[Identifiers.product(id: Self.lampID)].exists, "the cart lost its product")
    }

    // AL-01: Remove asks first, and only Remove empties the cart.
    @MainActor
    func testRemovingFromTheCartAsksFirst() {
        let app = ExampleApp.launch(signedIn: true)
        addProduct(Self.lampID, in: app)
        let row = app.buttons[Identifiers.product(id: Self.lampID)]

        row.swipeLeft()
        app.buttons[Identifiers.removeFromCart].firstMatch.tapWhenReady()
        app.alerts.buttons["Cancel"].tapWhenReady()
        XCTAssertTrue(row.waitForExistence(timeout: UITestSteps.timeout), "Cancel removed the product")
        row.swipeLeft()
        app.buttons[Identifiers.removeFromCart].firstMatch.tapWhenReady()
        app.alerts.buttons["Remove"].tapWhenReady()

        let empty = app.descendants(matching: .any)[Identifiers.cartEmpty]
        XCTAssertTrue(empty.waitForExistence(timeout: UITestSteps.timeout), "the cart kept the product")
    }

    // AL-02: a sold-out product stays out of the cart, and Notify me is confirmed on its page.
    @MainActor
    func testSoldOutProductOffersToNotify() {
        let app = ExampleApp.launch(shopPath: Self.soldOutPath)

        app.buttons[Identifiers.addToCart].tapWhenReady()
        app.alerts.buttons["Notify me"].tapWhenReady()

        let banner = app.descendants(matching: .any)[Identifiers.stockAlertSet]
        XCTAssertTrue(app.reveal(banner), "the page doesn't confirm the alert")
        XCTAssertFalse(app.buttons[Identifiers.addToCart].isEnabled)
    }

    // MA-10: a product that didn't load says so, and Try again loads it in place.
    @MainActor
    func testFailedProductLoadsOnTryAgain() {
        let app = ExampleApp.launch(shopPath: Self.lampPath, productFails: true)
        XCTAssertFalse(app.buttons[Identifiers.addToCart].exists)

        app.buttons[Identifiers.productRetry].tapWhenReady()

        XCTAssertTrue(app.buttons[Identifiers.addToCart].waitForExistence(timeout: UITestSteps.timeout))
        app.goBack()
        XCTAssertTrue(app.navigationBars[Self.shopTitle].waitForExistence(timeout: UITestSteps.timeout))
    }

    // MA-10: a search with no results names what was typed.
    @MainActor
    func testSearchWithoutResultsSaysSo() {
        let app = ExampleApp.launch()
        app.openTab(Self.searchTitle)

        app.textFields[Identifiers.searchField].type(Self.unknownWord)

        let status = app.staticTexts["No results for \u{201C}\(Self.unknownWord)\u{201D}"]
        XCTAssertTrue(status.waitForExistence(timeout: UITestSteps.timeout), "Search shows nothing")
    }

    // MA-11 and GD-02: Cancel on a changed address asks before it drops the change, and Discard
    // leaves the address as it was.
    @MainActor
    func testCancelOnChangedAddressAsksFirst() {
        let app = ExampleApp.launch(signedIn: true)
        app.openTab(Self.accountTitle)
        app.buttons[Identifiers.addressesButton].tapWhenReady()
        app.buttons[Identifiers.address(label: Self.homeLabel)].tapWhenReady()
        app.textFields[Identifiers.addressStreet].type(Self.newStreet)

        app.buttons[Identifiers.addressCancel].tapWhenReady()
        app.buttons[Identifiers.discardAddress].firstMatch.tapWhenReady()

        let home = app.buttons[Identifiers.address(label: Self.homeLabel)]
        XCTAssertTrue(home.waitUntilHittable(), "the form stayed open")
        XCTAssertFalse(home.label.contains(Self.newStreet), "the discarded change was kept")
    }

    @MainActor
    private func addProduct(_ id: Int, in app: XCUIApplication) {
        XCTAssertTrue(app.navigationBars[Self.shopTitle].waitForExistence(timeout: UITestSteps.timeout))
        app.buttons[Identifiers.product(id: id)].tapWhenReady()
        app.buttons[Identifiers.addToCart].tapWhenReady()
        XCTAssertTrue(app.buttons[Identifiers.checkout].waitForExistence(timeout: UITestSteps.timeout))
    }
}
