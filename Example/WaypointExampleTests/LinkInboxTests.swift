//
//  LinkInboxTests.swift
//  WaypointExampleTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleNavigation
import ExampleServices
import ExampleStore
import ExampleTestSupport
import Foundation
import Testing

@testable import WaypointExample

// What the link inbox does with a link that can't open yet: it waits for sign in or for a screen
// the app didn't present, survives the app closing, and is dropped on Cancel.
struct LinkInboxTests {
    private static let order = LinkSample.order.link
    private static let orderName = [
        "order 1042"
    ]
    private static let productName = [
        "product 1"
    ]
    private static let orderReason: [SignInReason] = [
        .waitingOrder(1042)
    ]
    private nonisolated static let refused: [LinkSample] = [
        .unknown,
        .badNumber,
        .missingProduct,
        .reviews,
    ]
    private static let twoDays: TimeInterval = 2 * 24 * 60 * 60

    @Test("A guest's order link waits, then opens the order after sign in")
    func guestOrderLinkOpensAfterSignIn() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let services = makeServices(store: store)
        let destination = FakeLinkDestination()
        let inbox = makeInbox(services: services, destination: destination)

        inbox.receive(try #require(URL(string: Self.order)))
        #expect(destination.opened.isEmpty)
        #expect(destination.reasons == Self.orderReason)

        services.session.signIn(.sample)
        destination.finishSignIn()

        #expect(destination.opened == Self.orderName)
        #expect(inbox.report?.title == "Opened after sign in")
        #expect(store.heldLink == nil)
    }

    @Test("Cancel drops the link that waited for sign in")
    func cancelDropsTheLink() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let destination = FakeLinkDestination()
        let inbox = makeInbox(services: makeServices(store: store), destination: destination)
        inbox.receive(try #require(URL(string: Self.order)))

        destination.cancelSignIn()

        #expect(destination.opened.isEmpty)
        #expect(store.heldLink == nil)
    }

    @Test("A link that waited for sign in opens at the next launch")
    func waitingLinkSurvivesALaunch() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let guest = FakeLinkDestination()
        let first = makeInbox(services: makeServices(store: store), destination: guest)
        first.receive(try #require(URL(string: Self.order)))
        #expect(guest.opened.isEmpty)

        store.account = .sample
        let destination = FakeLinkDestination()
        makeInbox(services: makeServices(store: store), destination: destination).start(with: nil)

        #expect(destination.opened == Self.orderName)
    }

    @Test("A link that waited for more than a day is dropped")
    func oldWaitingLinkIsDropped() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        store.account = .sample
        store.heldLink = HeldLink(
            url: try #require(URL(string: Self.order)),
            heldAt: Date(timeIntervalSinceNow: -Self.twoDays)
        )
        let destination = FakeLinkDestination()

        makeInbox(services: makeServices(store: store), destination: destination).start(with: nil)

        #expect(destination.opened.isEmpty)
        #expect(store.heldLink == nil)
    }

    @Test("A link under a screen the app didn't present opens once it closes")
    func linkWaitsForTheScreenOverTheApp() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let destination = FakeLinkDestination(isCovered: true)
        let inbox = makeInbox(services: makeServices(store: store), destination: destination)

        inbox.receive(try #require(URL(string: LinkSample.product.link)))
        #expect(inbox.waiting == .product(1))
        #expect(destination.opened.isEmpty)

        destination.close()

        #expect(inbox.waiting == nil)
        #expect(destination.opened == Self.productName)
    }

    @Test("Close it first closes the screen over the app, then opens the link")
    func dismissFirstClosesTheScreen() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let destination = FakeLinkDestination(isCovered: true)
        let inbox = makeInbox(services: makeServices(store: store), destination: destination)
        inbox.setScreenPolicy(.dismissFirst)

        inbox.receive(try #require(URL(string: LinkSample.product.link)))

        #expect(!destination.isCovered)
        #expect(destination.opened == Self.productName)
    }

    @Test("A notification opens its order, and a broken one changes nothing")
    func notificationOpensItsOrder() {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        store.account = .sample
        let destination = FakeLinkDestination()
        let inbox = makeInbox(services: makeServices(store: store), destination: destination)

        inbox.receive(notification: "{}")
        #expect(inbox.report?.isRefused == true)
        #expect(destination.opened.isEmpty)

        inbox.receive(notification: #"{"orderID": 1042}"#)
        #expect(destination.opened == Self.orderName)
    }

    @Test(
        "A link that leads nowhere changes nothing and says why",
        arguments: Self.refused
    )
    func refusedLinkChangesNothing(sample: LinkSample) {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let destination = FakeLinkDestination()
        let services = makeServices(store: store)
        let inbox = makeInbox(services: services, destination: destination)

        inbox.receive(typed: sample.link)

        #expect(destination.opened.isEmpty)
        #expect(inbox.report?.isRefused == true)
        #expect(services.events.entries.first?.outcome == .failed)
    }

    private func makeServices(store: LocalStore) -> AppServices {
        AppServices(
            launch: TestStore.launchOptions(),
            store: store
        )
    }

    private func makeInbox(
        services: AppServices,
        destination: FakeLinkDestination
    ) -> LinkInbox {
        let inbox = services.makeLinkInbox(toaster: Toaster())
        inbox.connect(to: destination)
        return inbox
    }
}
