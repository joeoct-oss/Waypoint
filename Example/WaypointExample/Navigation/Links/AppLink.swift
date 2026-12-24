//
//  AppLink.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// A place in the app a link can open, once its pattern has matched. `steps` says what opening it
// does, one step per line, so the Lab's link tester can show the plan before it runs.
//
// Stand-in for Waypoint: deep links. To port, delete this file and `LinkPattern`, and let each
// route declare its own patterns.
//
// Conformances:
// - `Hashable`, so two links can be compared.
package nonisolated enum AppLink: Hashable {
    case product(Int)
    case reviews(Int)
    case cart
    case order(Int)
    case checkout

    private static let cartPath = "Product(first in the cart), Cart"
    private static let checkoutStep = "Present(Checkout, .fullScreenCover)"

    // What the link opens, as a message names it.
    package var name: String {
        switch self {
        case .product(let id):
            return "product \(id)"
        case .reviews(let id):
            return "reviews of product \(id)"
        case .cart:
            return "the cart"
        case .order(let id):
            return "order \(id)"
        case .checkout:
            return "checkout"
        }
    }

    // Why a guest has to sign in before it opens, or `nil` when anyone can open it.
    package var signInReason: SignInReason? {
        switch self {
        case .order(let id):
            return .waitingOrder(id)
        case .checkout:
            return .waitingCheckout
        case .product, .reviews, .cart:
            return nil
        }
    }

    // Whether the link leads to a feature this build has turned off. Reviews have no screen yet.
    package var isTurnedOff: Bool {
        guard case .reviews = self else {
            return false
        }
        return true
    }

    // The steps of the one transaction that opens it.
    package var steps: [String] {
        switch self {
        case .product(let id):
            return Self.shopSteps(path: "Product(\(id))")
        case .reviews(let id):
            return Self.shopSteps(path: "Product(\(id)), Reviews")
        case .cart:
            return Self.shopSteps(path: Self.cartPath)
        case .order(let id):
            return Self.orderSteps(id: id)
        case .checkout:
            return Self.shopSteps(path: Self.cartPath) + [Self.checkoutStep]
        }
    }

    private static func shopSteps(path: String) -> [String] {
        [
            "SelectTab(.shop)",
            "SetPath [\(path)]",
        ]
    }

    private static func orderSteps(id: Int) -> [String] {
        [
            "SelectTab(.account)",
            "SetPath [Orders, Order(\(id))]",
        ]
    }
}
