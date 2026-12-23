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
// the orders it places, the window's account gate for Check out, its toaster, and the watch
// that checks a closed checkout went away. A test leaves out what it doesn't read.
package struct CartDependencies {
    package let catalog: any ProductCatalog
    package let store: LocalStore
    package let addresses: AddressBook
    package let gate: any AccountGating
    package let orders: OrderBook
    package let toaster: Toaster
    package let flowWatch: FlowWatch

    package init(
        catalog: any ProductCatalog,
        store: LocalStore,
        addresses: AddressBook,
        gate: any AccountGating,
        orders: OrderBook? = nil,
        toaster: Toaster? = nil,
        flowWatch: FlowWatch? = nil
    ) {
        self.catalog = catalog
        self.store = store
        self.addresses = addresses
        self.gate = gate
        self.orders = orders ?? OrderBook(store: store)
        self.toaster = toaster ?? Toaster()
        self.flowWatch = flowWatch ?? FlowWatch()
    }
}
