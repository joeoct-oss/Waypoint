//
//  JourneyTests.swift
//  ExampleServicesTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleServices
import Foundation
import Testing

// What an analytics tool would get from the reader's journey: one view per screen change, and each
// flow counted when it starts and when it ends.
struct JourneyTests {
    private static let pushed = """
        ┌─ 🧭 PUSH ▸ ProductDetailView ────────────────────┐
        │ coordinator  ShopCoordinator · same coordinator  │
        │ previous     ProductListView · 2.0 s there       │
        │ by           app · ShopCoordinator.swift:42      │
        │ route        Product (id: 4)                     │
        ├─ app ────────────────────────────────────────────┤
        │ route        Not a fact, a line of the tree      │
        └──────────────────────────────────────────────────┘
        """
    private static let shown = """
        ┌─ 🧭 SHOWN ▸ Shop ────────────────────────────────┐
        │ coordinator  ShopCoordinator                     │
        └──────────────────────────────────────────────────┘
        """
    private static let checkoutStarted = """
        ┌─ 🧭 FULL SCREEN ▸ Address · NEW FLOW ────────────┐
        │ coordinator  CartCoordinator · new flow checkout │
        │ by           app · CartCoordinator.swift:120     │
        └──────────────────────────────────────────────────┘
        """
    private static let checkoutFinished = """
        ┌─ 🧭 DISMISS ▸ Orders · COORDINATOR ENDED ────────┐
        │ by           app · MainCoordinator.swift:200     │
        │ ended        CartCoordinator · finished after 9 s│
        └──────────────────────────────────────────────────┘
        """
    private static let checkoutSwipedAway = """
        ┌─ 🧭 DISMISS ▸ Cart · FLOW ENDED ─────────────────┐
        │ by           user                                │
        │ ended        checkout flow · cancelled by the user after 3 s │
        └──────────────────────────────────────────────────┘
        """
    private static let flowOnly = """
        ┌─ 🧭 CHANGE ▸ Cart · FLOW ENDED ──────────────────┐
        │ ended        filter flow · finished after 1 s    │
        └──────────────────────────────────────────────────┘
        """

    @Test("Each screen is listed with the one before it, what brought it, and no route values")
    func screensAreListedWithTheirOrigin() throws {
        let journey = try makeJourney(Self.shown, Self.pushed)

        let screens = [
            "Product",
            "Shop",
        ]
        let latest = try #require(journey.views.first)
        #expect(journey.views.map(\.screen) == screens)
        #expect(latest.previous == "Shop")
        #expect(latest.origin == "app")
        #expect(journey.views.last?.previous == nil)
    }

    @Test("A flow that finishes counts as finished, by whichever name its end is reported")
    func finishedFlowIsCounted() throws {
        let journey = try makeJourney(Self.checkoutStarted, Self.checkoutFinished)

        let checkout = try #require(journey.flows.first)
        #expect(journey.flows.count == 1)
        #expect(checkout.name == "checkout")
        #expect(checkout.started == 1)
        #expect(checkout.finished == 1)
        #expect(checkout.cancelled == 0)
    }

    @Test("A flow the reader swipes away counts as cancelled")
    func swipedFlowIsCancelled() throws {
        let journey = try makeJourney(Self.checkoutStarted, Self.checkoutSwipedAway)

        let checkout = try #require(journey.flows.first)
        #expect(checkout.finished == 0)
        #expect(checkout.cancelled == 1)
        #expect(journey.views.first?.origin == "user")
    }

    @Test("A flow that ends behind the same screen adds no view")
    func endedFlowAloneAddsNoView() throws {
        let journey = try makeJourney(Self.flowOnly)

        #expect(journey.views.isEmpty)
        #expect(journey.flows.first?.finished == 1)
    }

    @Test("A log line that isn't a journey box changes nothing")
    func otherLinesAreIgnored() {
        #expect(JourneyBoxReader.read("Waypoint shop push Product") == nil)
    }

    private func makeJourney(_ boxes: String...) throws -> Journey {
        let journey = Journey()
        for box in boxes {
            let change = try #require(JourneyBoxReader.read(box))
            journey.record(change, at: Date())
        }
        return journey
    }
}
