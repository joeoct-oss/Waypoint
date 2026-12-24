//
//  Order.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import Foundation

// A past order, shown in Account: its number, what was in it, a status line and how far it has
// come. The samples are fixed data, like the products;
// `placed(id:products:)` makes the ones the reader places.
//
// Conformances:
// - `Hashable`, so an order can sit in a navigation path.
// - `Codable`, so an order can sit in an account route, which Waypoint can save and restore.
// - `Identifiable`, so lists can show orders without naming an id key path.
package nonisolated struct Order: Hashable, Codable, Identifiable {
    package static let all = [
        Order(
            id: 1042,
            productIDs: lampAndMug,
            statusLine: "Shipped · arrives tomorrow",
            stage: .shipped
        ),
        Order(
            id: 1031,
            productIDs: mug,
            statusLine: "Delivered Nov 2",
            stage: .delivered
        ),
        Order(
            id: 1007,
            productIDs: throwBlanket,
            statusLine: "Delivered Oct 12",
            stage: .delivered
        ),
    ]

    private static let lampAndMug = [
        1,
        2,
    ]
    private static let mug = [
        2
    ]
    private static let throwBlanket = [
        3
    ]

    // The number the first order the reader places takes: one above the newest sample.
    package static let firstPlacedID = 1043

    package let id: Int
    package let productIDs: [Int]
    package let statusLine: String
    package let stage: OrderStage

    package var products: [Product] {
        Product.products(withIDs: productIDs)
    }

    package var total: Decimal {
        Product.total(of: products)
    }

    // An order the reader just placed, before it ships.
    package static func placed(
        id: Int,
        products: [Product]
    ) -> Order {
        Order(
            id: id,
            productIDs: products.map(\.id),
            statusLine: "Placed · arrives in 2 days",
            stage: .placed
        )
    }
}

// How far an order has come, in the order an order's timeline shows the stages.
//
// Conformances:
// - `CaseIterable`, so the timeline lists every stage from this one declaration.
// - `Comparable`, so the timeline can tell a stage the order has reached from one it hasn't.
// - `Codable` (from the raw values), so an order with its stage can sit in an account route.
package nonisolated enum OrderStage: Int, CaseIterable, Comparable, Codable {
    case placed
    case shipped
    case delivered

    package var title: String {
        switch self {
        case .placed:
            return "Placed"
        case .shipped:
            return "Shipped"
        case .delivered:
            return "Delivered"
        }
    }

    package static func < (lhs: OrderStage, rhs: OrderStage) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
