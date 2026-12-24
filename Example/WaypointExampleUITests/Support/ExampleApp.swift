//
//  ExampleApp.swift
//  WaypointExampleUITests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import XCTest

// Launches the example app for a UI test, from a fresh install: as a guest, signed in, or
// straight into the Navigation Lab, or one of its demos. The splash is skipped, which saves a
// second on every launch, unless a test holds it up to see it. `systemLinks` draws the product
// page's related link as a system `NavigationLink`, and `missingDestination` makes it push a route
// with no destination in its stack. `productFails` makes each product fail to load until the reader
// tries again, and `link` opens the app from that link.
// `systemArguments` are the system's own, such as a text size or a right-to-left language.
enum ExampleApp {
    private static let yes = "YES"

    @MainActor
    static func launch(
        signedIn: Bool = false,
        lab: Bool = false,
        labExample: LabExample? = nil,
        splashSeconds: Int = 0,
        shopPath: [Int] = [],
        shopFollowUp: ShopFollowUp? = nil,
        systemLinks: Bool = false,
        missingDestination: Bool = false,
        labReviewsSeconds: Int? = nil,
        productFails: Bool = false,
        link: LinkSample? = nil,
        systemArguments: [String] = []
    ) -> XCUIApplication {
        // A fresh launch has no offer from an earlier test's sign in.
        UITestSteps.savePasswordOfferMayCome = false
        let app = XCUIApplication()
        let path = shopPath.isEmpty ? nil : shopPath.map(String.init).joined(separator: ",")
        let values: [(LaunchArgument, String?)] = [
            (LaunchArgument.clearData, yes),
            (LaunchArgument.signedIn, signedIn ? yes : nil),
            (LaunchArgument.lab, lab ? yes : nil),
            (LaunchArgument.labExample, labExample?.rawValue),
            (LaunchArgument.splashSeconds, String(splashSeconds)),
            (LaunchArgument.shopPath, path),
            (LaunchArgument.shopFollowUp, shopFollowUp?.rawValue),
            (LaunchArgument.systemLinks, systemLinks ? yes : nil),
            (LaunchArgument.missingDestination, missingDestination ? yes : nil),
            (LaunchArgument.labReviewsSeconds, labReviewsSeconds.map(String.init)),
            (LaunchArgument.productFails, productFails ? yes : nil),
            (LaunchArgument.link, link.map { sample in "\"\(sample.link)\"" }),
        ]
        app.launchArguments = values.flatMap { argument, value in argumentPair(argument, value) } + systemArguments
        app.launch()
        return app
    }

    // Goes to the Home Screen, which saves the reader's place, closes the app and opens it again as
    // a plain launch that keeps its data.
    @MainActor
    static func closeAndReopen(_ app: XCUIApplication) {
        XCUIDevice.shared.press(.home)
        XCTAssertTrue(app.wait(for: .runningBackground, timeout: UITestSteps.timeout), "the app stayed open")
        app.terminate()
        app.launchArguments = argumentPair(LaunchArgument.splashSeconds, "0")
        app.launch()
    }

    private static func argumentPair(
        _ argument: LaunchArgument,
        _ value: String?
    ) -> [String] {
        guard let value else {
            return []
        }
        return [argument.flag, value]
    }
}
