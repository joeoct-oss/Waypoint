//
//  HostedCheckoutCoordinator.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI
import Waypoint

// A short checkout the older UIKit basket starts: the address, then the review, whose Place order
// finishes the flow with the order's number. Cancel ends it with no result.
//
// Conformances:
// - `FlowCoordinator`, so its starter gets the order's number.
package final class HostedCheckoutCoordinator: FlowCoordinator {
    // The number of the order it placed.
    package typealias Output = Int

    private static let orderNumber = 1042

    package var rootName: String {
        "Checkout"
    }

    package var root: some View {
        HostedCheckoutStep(
            title: "Deliver to",
            detail: "12 Orbit Way, Springfield 40210",
            button: "Continue",
            identifier: Identifiers.hostedContinue,
            onContinue: { self.showReview() }
        )
        .toolbar { DemoCloseItem(onClose: { self.cancel() }) }
    }

    package var destinations: some Destinations {
        Destination(HostedReviewRoute.self) { _ in self.makeReviewScreen() }
    }

    package init() { }

    package func showReview() {
        router.push(HostedReviewRoute())
    }

    package func placeOrder() {
        finish(with: Self.orderNumber)
    }

    package func cancel() {
        router.dismissFlow()
    }

    private func makeReviewScreen() -> some View {
        HostedCheckoutStep(
            title: "Review",
            detail: "Two products, free shipping",
            button: "Place order",
            identifier: Identifiers.hostedPlace,
            onContinue: { self.placeOrder() }
        )
    }
}

// The checkout's last step.
//
// Conformances:
// - `TrackableScreen`, a `Route` the journey log names "Review".
struct HostedReviewRoute: TrackableScreen {
    static let screenName = "Review"
}

// One step of the checkout: what it asks, and the button that goes on.
package struct HostedCheckoutStep: View {
    let title: String
    let detail: String
    let button: String
    let identifier: String
    let onContinue: () -> Void

    package var body: some View {
        List {
            Section(title) {
                Text(detail)
            }
        }
        .exampleList()
        .navigationTitle("Checkout")
        .navigationBarTitleDisplayMode(.inline)
        .bottomActionBar { continueButton }
    }

    private var continueButton: some View {
        PrimaryActionButton(
            title: button,
            identifier: identifier,
            action: onContinue
        )
        .padding(Spacing.large)
    }
}
