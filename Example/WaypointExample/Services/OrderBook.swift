//
//  OrderBook.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleStore
import Observation

// The reader's orders, shared by checkout, which places them, and Account, Orders, which lists
// them newest first: the ones placed on this device, which the local store keeps, then the samples.
//
// Conformances:
// - `Observable` (from `@Observable`), so Account redraws when an order is placed.
@Observable
package final class OrderBook {
    private let store: LocalStore
    // `var` because `place(_:)` adds to it and `reload()` reads it again after Clear all data.
    private var placed: [Order]

    package var orders: [Order] {
        placed + Order.all
    }

    // How many orders are still on their way, for Account's Orders row.
    package var onTheirWayCount: Int {
        orders.filter { order in order.stage != .delivered }.count
    }

    package init(store: LocalStore) {
        self.store = store
        placed = store.placedOrders
    }

    package func order(id: Int) -> Order? {
        orders.first { order in order.id == id }
    }

    // Places an order for `products`, and returns it with its number.
    @discardableResult
    package func place(_ products: [Product]) -> Order {
        let order = Order.placed(
            id: Order.firstPlacedID + placed.count,
            products: products
        )
        placed.insert(order, at: 0)
        store.placedOrders = placed
        return order
    }

    package func reload() {
        placed = store.placedOrders
    }
}
