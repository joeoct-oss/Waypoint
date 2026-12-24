//
//  PlaceKeeperTests.swift
//  WaypointExampleTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleAccount
import ExampleNavigation
import ExampleProducts
import ExampleServices
import ExampleStore
import ExampleTestSupport
import Testing
import WaypointCore

@testable import WaypointExample

// Coming back where the reader left: the tab, its whole path and checkout, with what no longer
// exists left out.
struct PlaceKeeperTests {
    private static let lampID = 1
    private static let lampOnly = [
        lampID
    ]

    private nonisolated static let switchPositions = [
        true,
        false,
    ]

    @Test("The next launch opens the tab and the path the reader left")
    func nextLaunchComesBack() {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        store.account = .sample
        let left = makeMain(store: store)
        left.router.select(.account)
        left.account.showOrders()
        let path = left.sharedStack.state.path
        left.places.saveInBackground()

        let main = makeMain(store: store)
        main.places.restore()

        #expect(main.router.selection == .account)
        #expect(main.sharedStack.state.path == path)
        #expect(main.toaster.toast?.title == "Restored where you left")
    }

    @Test("Checkout comes back over the cart", arguments: Self.switchPositions)
    func checkoutComesBackWhenSheetsDo(bringsBackSheets: Bool) {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        store.account = .sample
        store.cartProductIDs = Self.lampOnly
        let main = makeMain(store: store)
        main.developer.update { preferences in
            preferences.bringsBackSheets = bringsBackSheets
        }
        main.places.saveSample(.checkout)

        main.places.restore()

        let expected = [
            AnyRoute(ProductRoute(id: Self.lampID)),
            AnyRoute(ShopCartRoute()),
        ]
        #expect(main.sharedStack.state.path == expected)
        #expect(main.cart.isCheckingOut == bringsBackSheets)
        #expect((main.toaster.toast?.title == "Checkout was not brought back") == !bringsBackSheets)
    }

    @Test("A route this version doesn't have is left out, and a renamed one still comes back")
    func missingRouteIsLeftOut() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let main = makeMain(store: store)
        main.places.saveSample(.olderVersion)

        main.places.restore()

        let expected = [
            AnyRoute(ProductRoute(id: Self.lampID)),
            AnyRoute(ShopCartRoute()),
        ]
        let toast = try #require(main.toaster.toast)
        #expect(main.sharedStack.state.path == expected)
        #expect(toast.title == "Restored partly")
        #expect(toast.outcome.contains("Shop.WishlistRoute"))
    }

    @Test("A guest doesn't come back to a screen that needs an account")
    func guestLosesAccountScreens() {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        store.account = .sample
        let left = makeMain(store: store)
        left.router.select(.account)
        left.account.showOrders()
        left.places.saveNow()
        store.account = nil

        let main = makeMain(store: store)
        main.places.restore()

        #expect(main.router.selection == .account)
        #expect(main.sharedStack.state.path.isEmpty)
    }

    @Test("Nothing is saved in the background once the reader turns it off")
    func backgroundSaveCanBeTurnedOff() {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let main = makeMain(store: store)
        main.developer.update { preferences in
            preferences.savesPlace = false
        }

        main.places.saveInBackground()

        #expect(main.places.savedLines.isEmpty)
    }

    // A launch of the app on `store`.
    private func makeMain(store: LocalStore) -> MainCoordinator {
        let launch = TestStore.launchOptions()
        let services = AppServices(launch: launch, store: store)
        return MainFactory(services: services, launch: launch)
            .makeCoordinator(onClearAllData: { })
    }
}
