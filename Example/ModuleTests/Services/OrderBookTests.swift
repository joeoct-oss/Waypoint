//
//  OrderBookTests.swift
//  ExampleServicesTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleServices
import ExampleStore
import ExampleTestSupport
import Testing

// The reader's orders: the sample ones, and each one they place, newest first and kept between
// launches.
struct OrderBookTests {
    private static let lampID = 1

    @Test("A placed order is first in the list with a number of its own")
    func placedOrderIsFirstWithItsOwnNumber() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let orders = OrderBook(store: store)
        let lamp = try #require(Product.find(id: Self.lampID))
        let products = [
            lamp
        ]

        let first = orders.place(products)
        let second = orders.place(products)

        #expect(orders.orders.first == second)
        #expect(first.products == products)
        #expect(Set(orders.orders.map(\.id)).count == orders.orders.count)
    }

    @Test("Placed orders are there after the next launch")
    func placedOrdersOutliveTheLaunch() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let lamp = try #require(Product.find(id: Self.lampID))
        let products = [
            lamp
        ]
        let placed = OrderBook(store: store).place(products)

        let nextLaunch = OrderBook(store: store)

        #expect(nextLaunch.orders.first == placed)
    }
}
