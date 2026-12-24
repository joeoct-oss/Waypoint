//
//  CartDependencies.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import ExampleNavigation
import ExampleServices
import ExampleStore

// What the Cart tab and checkout use, from `AppServices.cartDependencies(gate:)`: the catalog the
// cart's products come from, the store that keeps the cart and the orders, the saved addresses,
// the orders it places, the window's account gate for Check out and its toaster. A test that places
// no order and reads no toast leaves the last two out.
package struct CartDependencies {
    package let catalog: any ProductCatalog
    package let store: LocalStore
    package let addresses: AddressBook
    package let gate: any AccountGating
    package let orders: OrderBook
    package let toaster: Toaster

    package init(
        catalog: any ProductCatalog,
        store: LocalStore,
        addresses: AddressBook,
        gate: any AccountGating,
        orders: OrderBook? = nil,
        toaster: Toaster? = nil
    ) {
        self.catalog = catalog
        self.store = store
        self.addresses = addresses
        self.gate = gate
        self.orders = orders ?? OrderBook(store: store)
        self.toaster = toaster ?? Toaster()
    }
}
