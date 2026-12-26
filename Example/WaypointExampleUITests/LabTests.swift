//
//  LabTests.swift
//  WaypointExampleUITests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import XCTest

// The Navigation Lab's entry points: both branches, a placeholder on each, the launch arguments
// that open an entry directly, the Detail push flow, which runs for real, and the Lab tools: the
// event log and the navigation tree.
@MainActor
final class LabTests: XCTestCase {
    private static let lampID = 1
    private static let reviewStars = 4
    private static let postedReview = "4 stars"
    private static let pushedFlowMissing = "waypoint.pushedFlow.missing"
    private static let missingRouteName = "ProductReviewsRoute"
    // How the tree names the route of the screen it is shown on: the account flow, then the
    // route's case, with its private value folded.
    private static let currentRouteName = "Account: labTool"
    private static let applied = "applied"
    private static let failed = "failed"
    private static let shopTab = "Shop"
    private static let searchTab = "Search"
    private static let accountTab = "Account"
    private static let fewTabs = 2
    private static let allTabs = 4

    // The launch arguments open an entry directly: the UIKit branch's UIKit-kind sheet placeholder,
    // the one entry here that draws `PlaceholderViewController`. Back walks to the Lab, which shows
    // both branches, and on each branch the first entry that isn't built yet, a SwiftUI-kind one,
    // opens its placeholder from a tap. That every unbuilt entry has a placeholder and only the
    // runnable ones have a demo is `FlowEntryCatalogTests`.
    func testBranchesOpenTheirPlaceholders() throws {
        // Trial: an edited test.
        let entry = FlowEntry(
            branch: .uiKit,
            flow: .sheet,
            kind: .uiKit
        )
        let app = ExampleApp.launch(
            branch: entry.branch,
            flow: entry.flow,
            kind: entry.kind
        )
        let placeholder = app.otherElements[Identifiers.placeholder(entry)]
        XCTAssertTrue(placeholder.waitForExistence(timeout: UITestSteps.timeout), "the launch opened nothing")
        app.goBack()
        app.goBack()

        for branch in Branch.allCases {
            let card = app.buttons[Identifiers.branch(branch)]
            XCTAssertTrue(card.waitForExistence(timeout: UITestSteps.timeout), "missing \(branch.rawValue) branch")
        }
        for branch in Branch.allCases {
            open(branch, in: app)
            let unbuilt = FlowEntry.entries(in: branch).first { !$0.isRunnable }
            assertEntryOpensPlaceholder(try XCTUnwrap(unbuilt), in: app)
            app.goBack()
        }
    }

    func testEventLogListsOutcomes() {
        // Trial: an edited test.
        let app = ExampleApp.launch(
            signedIn: true,
            missingDestination: true
        )
        app.buttons[Identifiers.product(id: Self.lampID)].tapWhenReady()
        let relatedLink = app.buttons[Identifiers.relatedProduct]
        XCTAssertTrue(app.reveal(relatedLink))
        relatedLink.tap()
        let banner = app.descendants(matching: .any)[Identifiers.navigationIssue]
        XCTAssertTrue(banner.waitForExistence(timeout: UITestSteps.timeout))
        app.goBack()
        app.goBack()
        XCTAssertTrue(app.waitForTabBar(shown: true))

        app.openLabTool(.eventLog)

        let applied = app.descendants(matching: .any)[Identifiers.eventLogEntry(Self.applied)].firstMatch
        XCTAssertTrue(applied.waitForExistence(timeout: UITestSteps.timeout))
        let failed = app.descendants(matching: .any)[Identifiers.eventLogEntry(Self.failed)].firstMatch
        XCTAssertTrue(app.reveal(failed))
        XCTAssertTrue(failed.label.contains(Self.missingRouteName), failed.label)
    }

    func testNavigationTreeShowsCurrentRoute() {
        let app = ExampleApp.launch(lab: true)

        // The Lab tools sit below the branches and the stories, so the row is scrolled into view
        // before the tap.
        let row = app.buttons[Identifiers.labTool(.navigationTree)]
        XCTAssertTrue(app.reveal(row), "missing \(Identifiers.labTool(.navigationTree))")
        row.tap()

        let tree = app.staticTexts[Identifiers.navigationTree]
        XCTAssertTrue(tree.waitForExistence(timeout: UITestSteps.timeout))
        XCTAssertTrue(tree.label.contains(Self.currentRouteName), tree.label)
    }

    // TB-02: a product, then the cart, pushed in order; back pops one screen at a time.
    func testDetailPushAndBack() {
        let app = openDetailPush()

        app.buttons[Identifiers.product(id: 1)].tap()
        let product = app.descendants(matching: .any)[Identifiers.detailProduct]
        XCTAssertTrue(product.waitForExistence(timeout: UITestSteps.timeout))

        app.buttons[Identifiers.detailAddToCart].tap()
        let cart = app.descendants(matching: .any)[Identifiers.detailCart]
        XCTAssertTrue(cart.waitForExistence(timeout: UITestSteps.timeout))

        app.goBack()
        XCTAssertTrue(cart.waitForNonExistence(timeout: UITestSteps.timeout))
        XCTAssertTrue(product.exists, "back should pop the cart only")
    }

    // Write a review pushes a child flow on the Detail push stack, after the product. Back from the
    // review's first screen leaves the flow without a review, and the flow can be pushed again,
    // with its first screen drawn. Post review, which finishes the flow from its view with
    // `@FinishFlow`, then pops back to the product, which shows the stars.
    func testPushedReviewFlowOnTheSameStack() {
        let app = openDetailPush()
        let product = openLampProduct(in: app)
        let writeReview = app.buttons[Identifiers.detailWriteReview]
        let rating = app.descendants(matching: .any)[Identifiers.detailReviewRating]
        writeReview.tap()
        XCTAssertTrue(rating.waitForExistence(timeout: UITestSteps.timeout))
        app.goBack()
        XCTAssertTrue(rating.waitForNonExistence(timeout: UITestSteps.timeout))
        XCTAssertFalse(app.staticTexts[Identifiers.detailReviewPosted].exists, "Back posts no review")

        writeReview.tap()
        let missing = app.staticTexts[Self.pushedFlowMissing]
        let drawn = rating.waitForExistence(timeout: UITestSteps.timeout)
        XCTAssertTrue(drawn, missing.exists ? missing.label : "no rating and no debug text")
        app.buttons[Identifiers.detailReviewStars(Self.reviewStars)].tapWhenReady()
        app.buttons[Identifiers.detailReviewPost].tapWhenReady()
        let posted = app.staticTexts[Identifiers.detailReviewPosted]
        XCTAssertTrue(posted.waitForExistence(timeout: UITestSteps.timeout))
        XCTAssertTrue(posted.label.contains(Self.postedReview), "product says \(posted.label)")
        XCTAssertTrue(product.exists, "Post review should pop back to the product")
    }

    // TX-04: the Tabs story's tabs change at run time. Search stays selected when it stays, and
    // removing the selected Account tab falls back to Shop.
    func testTabsChangeAtRunTime() {
        let app = openEntry(.tabs)
        let change = app.buttons[Identifiers.tabsDemoChange]
        assertTabs(count: Self.fewTabs, selected: Self.shopTab, in: app)

        change.tapWhenReady()
        assertTabs(count: Self.allTabs, selected: Self.shopTab, in: app)
        app.tabBars.buttons[Self.searchTab].tap()
        change.tapWhenReady()
        assertTabs(count: Self.fewTabs, selected: Self.searchTab, in: app)

        change.tapWhenReady()
        app.tabBars.buttons[Self.accountTab].tap()
        assertTabs(count: Self.allTabs, selected: Self.accountTab, in: app)
        change.tapWhenReady()
        assertTabs(count: Self.fewTabs, selected: Self.shopTab, in: app)
    }

    // TB-03: Back to cart on a product with no cart under it recovers with `.popToRoot`, lands on
    // the shop list and says so in the toast.
    func testPopToMissingRouteRecovers() {
        let app = openDetailPush()

        app.buttons[Identifiers.product(id: 1)].tap()
        let backToCart = app.buttons[Identifiers.detailBackToCart]
        XCTAssertTrue(app.reveal(backToCart))
        backToCart.tap()

        // The toast first: it shows for 4 s from the call, and on a loaded Mac the pop below can
        // take longer than that, so it would be gone by the time the test looked for it.
        let recovered = "recovered routeNotInPath by=popToRoot"
        let toast = app.message(Identifiers.recoveredToast, containing: recovered)
        XCTAssertTrue(toast.waitForExistence(timeout: UITestSteps.timeout), "no \"\(recovered)\" toast")

        let product = app.descendants(matching: .any)[Identifiers.detailProduct]
        XCTAssertTrue(product.waitForNonExistence(timeout: UITestSteps.timeout))
        XCTAssertTrue(app.buttons[Identifiers.product(id: 1)].exists, "should land on the shop list")
    }

    // Opens the lamp from the Detail push list.
    @discardableResult
    private func openLampProduct(in app: XCUIApplication) -> XCUIElement {
        app.buttons[Identifiers.product(id: Self.lampID)].tap()
        let product = app.descendants(matching: .any)[Identifiers.detailProduct]
        XCTAssertTrue(product.waitForExistence(timeout: UITestSteps.timeout))
        return product
    }

    // Opens the SwiftUI branch's Detail push entry and waits for its shop list.
    private func openDetailPush() -> XCUIApplication {
        let app = openEntry(.detailPush)
        let firstProduct = app.buttons[Identifiers.product(id: 1)]
        XCTAssertTrue(firstProduct.waitForExistence(timeout: UITestSteps.timeout))
        return app
    }

    private func openEntry(_ entry: FlowEntry) -> XCUIApplication {
        let app = ExampleApp.launch(lab: true)
        open(entry.branch, in: app)
        let button = app.buttons[Identifiers.entry(entry)]
        XCTAssertTrue(app.reveal(button), "missing \(Identifiers.entry(entry))")
        button.tap()
        return app
    }

    private func assertTabs(
        count: Int,
        selected tab: String,
        in app: XCUIApplication,
        line: UInt = #line
    ) {
        let selection = app.descendants(matching: .any)[Identifiers.tabsDemoSelection]
        XCTAssertTrue(selection.waitForExistence(timeout: UITestSteps.timeout), line: line)
        XCTAssertEqual(app.tabBars.buttons.count, count, line: line)
        let text = selection.label + " " + (selection.value as? String ?? "")
        XCTAssertTrue(text.contains(tab), text, line: line)
    }

    private func assertEntryOpensPlaceholder(
        _ entry: FlowEntry,
        in app: XCUIApplication
    ) {
        let button = app.buttons[Identifiers.entry(entry)]
        XCTAssertTrue(app.reveal(button), "missing \(Identifiers.entry(entry))")
        button.tap()

        let placeholder = app.otherElements[Identifiers.placeholder(entry)]
        XCTAssertTrue(
            placeholder.waitForExistence(timeout: UITestSteps.timeout),
            "\(Identifiers.entry(entry)) opened nothing"
        )
        app.goBack()
    }

    private func open(
        _ branch: Branch,
        in app: XCUIApplication
    ) {
        let card = app.buttons[Identifiers.branch(branch)]
        XCTAssertTrue(card.waitForExistence(timeout: UITestSteps.timeout))
        card.tap()
    }
}
