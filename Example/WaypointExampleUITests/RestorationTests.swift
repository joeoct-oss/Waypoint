//
//  RestorationTests.swift
//  WaypointExampleUITests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import XCTest

// Coming back where the reader left, and the Lab's tools for restoration, the journey, closed flows
// and strict mode, in the running app.
@MainActor
final class RestorationTests: XCTestCase {
    private static let lampOnly = [
        1
    ]
    private static let lamp = "Orbit Lamp"
    private static let cart = "Cart"
    private static let restored = "Restored partly"
    private static let strictFailure = "Strict mode: counted as a failure"

    // RS-01: a product left open is open again after the app closes, with Shop under it.
    func testProductIsThereAfterTheAppCloses() {
        let app = ExampleApp.launch(shopPath: Self.lampOnly)
        XCTAssertTrue(app.navigationBars[Self.lamp].waitForExistence(timeout: UITestSteps.timeout))

        ExampleApp.closeAndReopen(app)

        XCTAssertTrue(app.navigationBars[Self.lamp].waitForExistence(timeout: UITestSteps.timeout))
        app.goBack()
        XCTAssertTrue(app.waitForTabBar(shown: true), "Back didn't land on Shop")
    }

    // RS-03: a place from an older version comes back without the route that is gone.
    func testOlderPlaceComesBackPartly() {
        let app = ExampleApp.launch(labExample: .partlyRestored)

        let toast = app.message(Identifiers.toast, containing: Self.restored)
        XCTAssertTrue(toast.waitForExistence(timeout: UITestSteps.timeout))
        XCTAssertTrue(app.navigationBars[Self.cart].waitForExistence(timeout: UITestSteps.timeout))
        app.goBack()
        XCTAssertTrue(app.navigationBars[Self.lamp].waitForExistence(timeout: UITestSteps.timeout))
    }

    // DB-05: the sample flow the tool keeps on purpose is named as not released.
    func testKeptFlowIsNamed() {
        let app = ExampleApp.launch(lab: true)
        app.openLabTool(.releasedFlows)

        app.buttons[Identifiers.flowsSample].tapWhenReady()

        let leak = app.descendants(matching: .any)[Identifiers.flowAlive]
        XCTAssertTrue(leak.waitForExistence(timeout: UITestSteps.timeout))
    }

    // AN-01: the journey lists the screens the reader went through.
    func testJourneyListsScreens() {
        let app = ExampleApp.launch(lab: true)
        app.openLabTool(.journey)

        let screen = app.descendants(matching: .any)[Identifiers.journeyScreen].firstMatch
        XCTAssertTrue(screen.waitForExistence(timeout: UITestSteps.timeout))
    }

    // TS-01: with strict mode on, a call the app's fallback recovers shows in a red toast.
    func testStrictModeShowsARecoveredCall() {
        let app = ExampleApp.launch(lab: true)
        app.openLabTool(.developerSettings)
        app.switches[Identifiers.strictMode].turnOn()
        app.goBack()
        app.goBack()

        let missingPop = app.buttons[Identifiers.tryMissingPop]
        XCTAssertTrue(app.reveal(missingPop), "missing \(Identifiers.tryMissingPop)")
        missingPop.tapWhenReady()

        let toast = app.message(Identifiers.toast, containing: Self.strictFailure)
        XCTAssertTrue(toast.waitForExistence(timeout: UITestSteps.timeout))
    }
}
