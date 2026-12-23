//
//  LinkTests.swift
//  WaypointExampleUITests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import XCTest

// Links, sign in and guards in the running app: a link opens its screen with the whole path under
// it, waits for sign in or for a system sheet, or changes nothing and says why.
@MainActor
final class LinkTests: XCTestCase {
    private static let lamp = "Orbit Lamp"
    private static let order = "Order 1042"
    private static let cart = "Cart"
    private static let orders = "Orders"
    private static let linkTester = "Link tester"
    private static let waiting = "A link is waiting"
    private static let sessionEnded = "Your session ended"
    private static let email = "nova@example.com"
    private static let password = "orbit123"

    // DL-01: a product link from the Lab opens the product in Shop, and Back goes to Shop.
    func testProductLinkOpensInShop() {
        let app = ExampleApp.launch(labExample: .productLink)
        XCTAssertTrue(app.navigationBars[Self.lamp].waitForExistence(timeout: UITestSteps.timeout))

        app.goBack()

        XCTAssertTrue(app.waitForTabBar(shown: true), "Back didn't land on Shop")
        XCTAssertTrue(app.tabBars.buttons["Shop"].isSelected)
    }

    // DL-02: a guest's order link says it waits, and opens the order after sign in.
    func testOrderLinkWaitsForSignIn() {
        let app = ExampleApp.launch(link: .order)
        let reason = app.staticTexts[Identifiers.signInReason]
        XCTAssertTrue(reason.waitForExistence(timeout: UITestSteps.timeout), "sign in didn't open")
        XCTAssertTrue(reason.label.hasPrefix(Self.waiting), reason.label)

        signIn(in: app)

        XCTAssertTrue(app.navigationBars[Self.order].waitForExistence(timeout: UITestSteps.timeout))
        app.closeSavePasswordOffer()
        app.goBack()
        XCTAssertTrue(app.navigationBars[Self.orders].waitForExistence(timeout: UITestSteps.timeout))
    }

    // DL-02: Cancel drops the link and leaves the shop as it was.
    func testCancelDropsTheWaitingLink() {
        let app = ExampleApp.launch(link: .order)
        app.buttons[Identifiers.authCancel].tapWhenReady()

        XCTAssertTrue(app.waitForTabBar(shown: true))
        XCTAssertFalse(app.navigationBars[Self.order].exists, "the order opened without an account")
    }

    // DL-03 and GD-03: a link that leads nowhere, and one to a feature that is off, stay on the
    // tester and say why.
    func testRefusedLinkStaysAndSaysWhy() {
        let app = ExampleApp.launch(signedIn: true)
        app.openLabTool(.linkTester)

        open(.badNumber, in: app, expecting: "expected Int")
        open(.reviews, in: app, expecting: "FeatureGuard denied")

        XCTAssertTrue(app.navigationBars[Self.linkTester].exists, "a refused link left the tester")
    }

    // LK-01: the tester shows the plan first, and closing checkout lands on the cart.
    func testCheckoutLinkOpensOverTheCart() {
        let app = ExampleApp.launch(signedIn: true, link: .product)
        app.buttons[Identifiers.addToCart].tapWhenReady()
        app.openLabTool(.linkTester)
        pick(.checkout, in: app)
        let lastStep = app.staticTexts[Identifiers.linkStep(3)]
        XCTAssertTrue(lastStep.waitForExistence(timeout: UITestSteps.timeout), "no plan")
        app.swipeDown()
        app.buttons[Identifiers.linkOpen].tapWhenReady()

        app.buttons[Identifiers.closeCheckout].tapWhenReady()

        XCTAssertTrue(app.navigationBars[Self.cart].waitForExistence(timeout: UITestSteps.timeout))
        app.goBack()
        XCTAssertTrue(app.navigationBars[Self.lamp].waitForExistence(timeout: UITestSteps.timeout))
    }

    // SH-08: a link that comes while the share sheet is up opens once the sheet closes.
    func testLinkWaitsForTheShareSheet() throws {
        let app = ExampleApp.launch(signedIn: true, link: .product)
        app.buttons[Identifiers.productShare].tapWhenReady()
        let sheet = app.otherElements["ActivityListView"]
        try XCTSkipUnless(
            sheet.waitForExistence(timeout: UITestSteps.timeout),
            "this iOS shows the share sheet outside the app"
        )
        let link = try XCTUnwrap(URL(string: LinkSample.order.link))

        XCUIDevice.shared.system.open(link)

        let waiting = app.descendants(matching: .any)[Identifiers.linkWaiting]
        XCTAssertTrue(waiting.waitForExistence(timeout: UITestSteps.timeout), "the link didn't wait")
        sheet.swipeDown(velocity: .fast)
        XCTAssertTrue(app.navigationBars[Self.order].waitForExistence(timeout: UITestSteps.timeout))
    }

    // AU-08: the session ends while the reader uses the app, and Orders stays under sign in.
    func testEndedSessionKeepsOrdersInPlace() {
        let app = ExampleApp.launch(signedIn: true)
        app.openTab(UITestSteps.accountTabTitle)
        app.buttons[Identifiers.settingsButton].tapWhenReady()
        app.buttons[Identifiers.expireSession].tapWhenReady()
        app.goBack()
        app.buttons[Identifiers.ordersButton].tapWhenReady()

        let reason = app.staticTexts[Identifiers.signInReason]
        XCTAssertTrue(reason.waitForExistence(timeout: UITestSteps.timeout), "sign in didn't open")
        XCTAssertTrue(reason.label.hasPrefix(Self.sessionEnded), reason.label)
        signIn(in: app)

        XCTAssertTrue(app.buttons[Identifiers.order(id: 1042)].waitForExistence(timeout: UITestSteps.timeout))
        app.closeSavePasswordOffer()
        let ended = app.descendants(matching: .any)[Identifiers.sessionEnded]
        XCTAssertTrue(ended.waitForNonExistence(timeout: UITestSteps.timeout), "Orders still says it ended")
    }

    private func open(
        _ sample: LinkSample,
        in app: XCUIApplication,
        expecting text: String
    ) {
        pick(sample, in: app)
        app.swipeDown()
        app.buttons[Identifiers.linkOpen].tapWhenReady()
        let refused = app.message(Identifiers.linkRefused, containing: text)
        XCTAssertTrue(refused.waitForExistence(timeout: UITestSteps.timeout), "nothing says \(text)")
    }

    private func pick(
        _ sample: LinkSample,
        in app: XCUIApplication
    ) {
        let row = app.buttons[Identifiers.linkSample(sample)]
        XCTAssertTrue(app.reveal(row), "missing \(sample.rawValue)")
        row.tap()
    }

    private func signIn(in app: XCUIApplication) {
        app.textFields[Identifiers.signInEmail].type(Self.email)
        app.secureTextFields[Identifiers.signInPassword].type(Self.password)
        app.buttons[Identifiers.signInButton].tapWhenReady()
    }
}
