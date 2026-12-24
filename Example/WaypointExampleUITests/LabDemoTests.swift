//
//  LabDemoTests.swift
//  WaypointExampleUITests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import XCTest

// The Lab's catalog of capabilities and the demos new to it: the back button menu, a tab tapped
// again, the details sheet that resizes, and the root switch with its sheet and queued call.
@MainActor
final class LabDemoTests: XCTestCase {
    private static let shopTab = "Shop"
    private static let searchTab = "Search"
    private static let swiftUITitle = "SwiftUI"
    private static let uiKitTitle = "UIKit"
    private static let menuPress: TimeInterval = 1.2
    private static let queued = "queued"
    private static let large = "Large"
    // How long a drag waits for the demo to name the new size before it drags again.
    private static let settleTimeout: TimeInterval = 3
    private static let byReader = NSPredicate(format: "label CONTAINS 'by user'")

    // HB-03: every capability is listed, its demos say whether they run, and one that is Soon can't
    // be run.
    func testCatalogListsEveryCapability() {
        let app = ExampleApp.launch(lab: true)
        for capability in LabCapability.allCases {
            let row = app.buttons[Identifiers.labCapability(capability)]
            XCTAssertTrue(app.reveal(row), "missing \(capability.rawValue)")
        }

        app.buttons[Identifiers.labCapability(.mixed)].tapWhenReady()
        app.buttons["UIKit"].firstMatch.tapWhenReady()
        let mixed = app.buttons[Identifiers.labExample(.swiftUIInUIKit)]
        XCTAssertTrue(mixed.waitForExistence(timeout: UITestSteps.timeout))
        XCTAssertTrue(mixed.isEnabled, "a mixed demo runs whichever kind is picked")
        app.goBack()
        let guards = app.buttons[Identifiers.labCapability(.guards)]
        XCTAssertTrue(app.reveal(guards), "missing the guards")
        guards.tapWhenReady()

        let soon = app.buttons[Identifiers.labExample(.unsavedChanges)]
        XCTAssertTrue(soon.waitForExistence(timeout: UITestSteps.timeout))
        XCTAssertFalse(soon.isEnabled, "a demo marked Soon can be run")
    }

    // HB-03: a demo that closed says what it did, on the capability it belongs to.
    func testFinishedDemoSaysWhatItDid() {
        let app = ExampleApp.launch(labExample: .changeTabs)
        app.buttons[Identifiers.tabsDemoChange].tapWhenReady()
        app.buttons[Identifiers.labDemoClose].firstMatch.tapWhenReady()

        let finished = app.descendants(matching: .any)[Identifiers.labFinished]
        XCTAssertTrue(finished.waitForExistence(timeout: UITestSteps.timeout), "no finished panel")
        app.buttons[Identifiers.labFinishedLog].tapWhenReady()
        XCTAssertTrue(app.navigationBars["Event log"].waitForExistence(timeout: UITestSteps.timeout))
    }

    // TB-04: the back button's menu jumps from the cart to Shop, and the log has it as the
    // reader's.
    func testBackMenuJumpsToTheRoot() {
        let app = ExampleApp.launch(labExample: .backMenu)
        let cart = app.descendants(matching: .any)[Identifiers.detailCart]
        XCTAssertTrue(cart.waitForExistence(timeout: UITestSteps.timeout))

        app.navigationBars["Cart"].buttons.firstMatch.press(forDuration: Self.menuPress)
        app.buttons.matching(NSPredicate(format: "label == %@", Self.shopTab)).firstMatch.tapWhenReady()

        let list = app.descendants(matching: .any)[Identifiers.detailList]
        XCTAssertTrue(list.waitForExistence(timeout: UITestSteps.timeout), "the menu didn't go to Shop")
        app.buttons[Identifiers.labDemoClose].firstMatch.tapWhenReady()
        let change = app.staticTexts.matching(Self.byReader).firstMatch
        XCTAssertTrue(change.waitForExistence(timeout: UITestSteps.timeout), "the log misses the jump")
    }

    // TX-01: a second tap on a tab goes to its root, and the other tab keeps its stack.
    func testReselectedTabGoesToItsRoot() {
        let app = ExampleApp.launch(labExample: .reselect)
        let push = app.buttons[Identifiers.tabsDemoPush]
        let pushed = app.descendants(matching: .any)[Identifiers.tabsDemoPushed]
        push.tapWhenReady()
        XCTAssertTrue(pushed.waitForExistence(timeout: UITestSteps.timeout))
        app.tabBars.buttons[Self.searchTab].tap()
        push.tapWhenReady()
        XCTAssertTrue(pushed.waitForExistence(timeout: UITestSteps.timeout))

        app.tabBars.buttons[Self.searchTab].tap()
        XCTAssertTrue(pushed.waitForNonExistence(timeout: UITestSteps.timeout), "Search kept its stack")

        app.tabBars.buttons[Self.shopTab].tap()
        XCTAssertTrue(pushed.waitForExistence(timeout: UITestSteps.timeout), "Shop lost its stack")
    }

    // SH-02: the details sheet opens at medium, and dragging it up makes it large.
    func testDetailsSheetResizes() {
        let app = ExampleApp.launch(labExample: .resizeSheet)
        app.buttons[Identifiers.detailsOpen].tapWhenReady()
        let bar = app.navigationBars["Details"]
        XCTAssertTrue(bar.waitForExistence(timeout: UITestSteps.timeout))

        let size = app.descendants(matching: .any)[Identifiers.detailsSize]
        XCTAssertTrue(size.waitForExistence(timeout: UITestSteps.timeout))
        XCTAssertTrue(dragToLarge(bar, showing: size, in: app), "the demo didn't say the sheet is large")
    }

    // LG-01 and LG-02: a wrong password says so, and signing in replaces the login with the tabs.
    func testSigningInReplacesTheLogin() {
        let app = ExampleApp.launch(labExample: .signIn)
        app.textFields[Identifiers.rootLoginEmail].type("sam@example.com")
        app.secureTextFields[Identifiers.rootLoginPassword].type("wrong")
        app.buttons[Identifiers.rootLoginSubmit].tapWhenReady()
        let error = app.descendants(matching: .any)[Identifiers.rootLoginError]
        XCTAssertTrue(error.waitForExistence(timeout: UITestSteps.timeout), "a wrong password said nothing")

        app.buttons[Identifiers.rootLoginDemoAccount].tapWhenReady()

        XCTAssertTrue(app.buttons[Identifiers.detailsOpen].waitForExistence(timeout: UITestSteps.timeout))
        XCTAssertFalse(app.buttons[Identifiers.rootLoginSubmit].exists, "the login is still there")
    }

    // LG-03: Sign out asks first, and Cancel keeps the tabs.
    func testSigningOutAsksFirst() {
        let app = ExampleApp.launch(labExample: .signOut)
        let signOut = app.buttons[Identifiers.rootSignOut]
        signOut.tapWhenReady()
        app.alerts.buttons["Cancel"].tapWhenReady()
        XCTAssertTrue(signOut.exists)

        signOut.tapWhenReady()
        app.alerts.buttons["Sign out"].tapWhenReady()

        XCTAssertTrue(app.buttons[Identifiers.rootLoginSubmit].waitForExistence(timeout: UITestSteps.timeout))
    }

    // LG-04: the session ends over an open sheet, and Sign in leaves only the login.
    func testEndedSessionClosesTheSheet() {
        let app = ExampleApp.launch(labExample: .expiredSession)
        app.buttons[Identifiers.detailsOpen].tapWhenReady()
        app.buttons[Identifiers.rootExpire].tapWhenReady()

        app.alerts.buttons["Sign in"].tapWhenReady()

        XCTAssertTrue(app.staticTexts["Sign in again"].waitForExistence(timeout: UITestSteps.timeout))
        XCTAssertTrue(app.navigationBars["Details"].waitForNonExistence(timeout: UITestSteps.timeout))
    }

    // TX-03: What's new is queued while the tabs change, then shows over them.
    func testQueuedCallShowsAfterTheChange() {
        let app = ExampleApp.launch(labExample: .queuedCall)
        app.buttons[Identifiers.rootLoginDemoAccount].tapWhenReady()

        app.buttons[Identifiers.whatsNewContinue].tapWhenReady()

        let outcome = app.descendants(matching: .any)[Identifiers.queuedOutcome]
        XCTAssertTrue(outcome.waitForExistence(timeout: UITestSteps.timeout))
        let text = outcome.label + " " + (outcome.value as? String ?? "")
        XCTAssertTrue(text.contains(Self.queued), text)
    }

    // Drags the sheet up until the demo names its large size, at most `maxTaps` times.
    private func dragToLarge(
        _ bar: XCUIElement,
        showing size: XCUIElement,
        in app: XCUIApplication
    ) -> Bool {
        let isLarge = NSPredicate(format: "label CONTAINS %@ OR value CONTAINS %@", Self.large, Self.large)
        for _ in 0..<UITestSteps.maxTaps {
            bar.dragSheetUp(in: app)
            let expected = [
                XCTNSPredicateExpectation(predicate: isLarge, object: size)
            ]
            if XCTWaiter().wait(for: expected, timeout: Self.settleTimeout) == .completed {
                return true
            }
        }
        return false
    }
}
