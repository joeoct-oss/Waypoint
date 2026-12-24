//
//  LinkJourneyTests.swift
//  WaypointExampleTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleAccount
import ExampleCatalog
import ExampleNavigation
import ExampleProducts
import ExampleServices
import ExampleStore
import ExampleTestSupport
import Foundation
import Testing
import WaypointCore

@testable import WaypointExample

// What a link leaves on the main tabs: the right tab, the whole path under the screen it opens, and
// nothing a router had presented.
struct LinkJourneyTests {
    private static let lampID = 1
    private static let lampOnly = [
        lampID
    ]
    private static let nothing: [Int] = []

    @Test("A product link opens the product in Shop from any tab, and closes what was open")
    func productLinkOpensInShop() {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let main = makeMain(store: store)
        main.router.select(.cart)
        main.cart.checkOut()

        let path = [AnyRoute(ProductRoute(id: Self.lampID))]
        main.links.receive(typed: LinkSample.product.link)

        #expect(main.router.selection == .shop)
        #expect(main.sharedStack.state.path == path)
        #expect(!main.cart.isCheckingOut)
    }

    @Test("A checkout link opens checkout over the cart, so closing it lands on the cart")
    func checkoutLinkOpensOverTheCart() {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let main = makeMain(store: store)

        main.links.receive(typed: LinkSample.checkout.link)
        #expect(main.cart.isCheckingOut)
        #expect(main.cart.checkout != nil)

        main.cart.leaveCheckout()

        let expected = [
            AnyRoute(ProductRoute(id: Self.lampID)),
            AnyRoute(ShopCartRoute()),
        ]
        #expect(!main.cart.isCheckingOut)
        #expect(main.sharedStack.state.path == expected)
    }

    @Test("An order link opens the order over Orders in Account")
    func orderLinkOpensInAccount() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let main = makeMain(store: store)
        let order = try #require(Order.all.first)

        main.links.receive(typed: LinkSample.order.link)

        let expected = [
            AnyRoute(AccountRoute.orders),
            AnyRoute(AccountRoute.order(order)),
        ]
        #expect(main.router.selection == .account)
        #expect(main.sharedStack.state.path == expected)
    }

    @Test("A cart link opens the Cart tab when the cart is empty")
    func cartLinkOpensTheEmptyCart() {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let main = makeMain(store: store, cart: Self.nothing)

        main.links.receive(typed: LinkSample.cart.link)

        #expect(main.router.selection == .cart)
        #expect(main.sharedStack.state.path.isEmpty)
    }

    @Test("A refused link leaves the reader where they were")
    func refusedLinkKeepsThePath() {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let main = makeMain(store: store)
        main.router.select(.account)
        main.account.showSettings()
        let path = main.sharedStack.state.path

        main.links.receive(typed: LinkSample.reviews.link)

        #expect(main.router.selection == .account)
        #expect(main.sharedStack.state.path == path)
    }

    @Test("Orders stays in place when the session ends, until the reader signs in again")
    func ordersStaysWhenTheSessionEnds() {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let services = makeServices(store: store)
        let main = makeMain(services: services)
        main.router.select(.account)
        main.account.showOrders()
        let path = main.sharedStack.state.path

        main.account.ordersLoader.expireSession()
        main.account.ordersLoader.load()
        #expect(main.account.ordersLoader.isSessionEnded)
        #expect(main.sharedStack.state.path == path)

        services.session.signIn(.sample)
        #expect(!main.account.ordersLoader.isSessionEnded)
        #expect(main.sharedStack.state.path == path)
    }

    private func makeServices(store: LocalStore) -> AppServices {
        store.account = .sample
        return AppServices(
            launch: TestStore.launchOptions(),
            store: store
        )
    }

    // A signed-in reader with the lamp in the cart.
    private func makeMain(
        store: LocalStore,
        cart: [Int] = lampOnly
    ) -> MainCoordinator {
        store.cartProductIDs = cart
        return makeMain(services: makeServices(store: store))
    }

    private func makeMain(services: AppServices) -> MainCoordinator {
        MainFactory(services: services, launch: TestStore.launchOptions())
            .makeCoordinator(onClearAllData: { })
    }
}
