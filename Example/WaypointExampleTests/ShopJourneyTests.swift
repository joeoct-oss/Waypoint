//
//  ShopJourneyTests.swift
//  WaypointExampleTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleAccount
import ExampleAddresses
import ExampleCart
import ExampleNavigation
import ExampleServices
import ExampleStore
import ExampleTestSupport
import Testing
import WaypointCore

@testable import WaypointExample

// What the main tabs do at the edges of a journey: after an order, on leaving checkout, when a
// product leaves the cart, and when an address changes.
struct ShopJourneyTests {
    private static let lampID = 1

    @Test("View order closes checkout and opens the order in Account")
    func viewOrderOpensTheOrderInAccount() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let main = makeMain(store: store)
        main.cart.checkOut()
        main.cart.placeOrder()
        let order = try #require(main.cart.placedOrder)

        main.cart.viewOrder()

        let expected = [
            AnyRoute(AccountRoute.orders),
            AnyRoute(AccountRoute.order(order)),
        ]
        #expect(main.router.selection == .account)
        #expect(main.sharedStack.state.path == expected)
        #expect(!main.cart.isCheckingOut)
        #expect(main.cart.products.isEmpty)
    }

    @Test("Leaving checkout keeps the cart and says checkout closed")
    func leavingCheckoutKeepsTheCart() {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let main = makeMain(store: store)
        let products = main.cart.products
        main.cart.checkOut()
        main.cart.showPayment()

        main.cart.leaveCheckout()

        #expect(!main.cart.isCheckingOut)
        #expect(main.cart.products == products)
        #expect(main.toaster.toast?.title == "Checkout closed")
    }

    @Test("Removing a product takes it out of the cart and names it")
    func removingProductNamesIt() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let main = makeMain(store: store)
        let lamp = try #require(main.cart.products.first)

        main.cart.remove(lamp)

        #expect(main.cart.products.isEmpty)
        #expect(main.badge(for: .cart) == 0)
        #expect(main.toaster.toast?.title == "Removed \(lamp.name)")
    }

    @Test("Saving an edited address closes the form on the same screen")
    func savingEditedAddressClosesTheForm() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let main = makeMain(store: store)
        main.router.select(.account)
        main.account.showAddresses()
        let path = main.sharedStack.state.path
        let home = try #require(main.account.addressEditor.addresses.first)
        main.account.showEditAddress(home)
        let draft = try #require(main.account.addressEditor.draft)
        draft.street = "14 Orbit Way"

        main.account.addressEditor.save(draft.address, over: main.account.router)

        #expect(main.account.addressEditor.addresses.first?.street == "14 Orbit Way")
        #expect(!main.account.addressEditor.isShowing(over: main.account.router))
        #expect(main.sharedStack.state.path == path)
    }

    @Test("Deleting an address stays on Addresses and names it")
    func deletingAddressStaysOnAddresses() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let main = makeMain(store: store)
        main.router.select(.account)
        main.account.showAddresses()
        let path = main.sharedStack.state.path
        let home = try #require(main.account.addressEditor.addresses.first)

        main.account.addressEditor.delete(home)

        #expect(!main.account.addressEditor.addresses.contains(home))
        #expect(main.sharedStack.state.path == path)
        #expect(main.toaster.toast?.title == "\(home.label) deleted")
    }

    @Test("An address form holds its sheet only while something changed")
    func addressFormHoldsItsSheetWhileChanged() throws {
        let home = try #require(Address.samples.first)
        let draft = AddressDraft(address: home)

        #expect(!draft.hasChanges)
        draft.city = "Shelbyville"
        #expect(draft.hasChanges)
        draft.city = home.city
        #expect(!draft.hasChanges)
    }

    // A signed-in reader with the lamp in the cart.
    private func makeMain(store: LocalStore) -> MainCoordinator {
        store.account = .sample
        store.cartProductIDs = [Self.lampID]
        let launch = TestStore.launchOptions()
        let services = AppServices(
            launch: launch,
            store: store
        )
        return MainFactory(services: services, launch: launch).makeCoordinator(onClearAllData: { })
    }
}
