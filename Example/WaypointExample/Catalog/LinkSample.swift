//
//  LinkSample.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// The links the Lab's link tester offers, and what each one shows. The Lab's own link demos send
// them too.
//
// Conformances:
// - `String` raw values, so each sample has a stable name in accessibility identifiers.
// - `CaseIterable`, so the tester lists every sample.
package nonisolated enum LinkSample: String, CaseIterable {
    case product
    case cart
    case order
    case checkout
    case unknown
    case badNumber
    case missingProduct
    case reviews

    package var link: String {
        switch self {
        case .product:
            return "myshop://product/1"
        case .cart:
            return "https://example.com/cart"
        case .order:
            return "myshop://orders/1042"
        case .checkout:
            return "myshop://checkout"
        case .unknown:
            return "myshop://promo/spring"
        case .badNumber:
            return "myshop://product/abc"
        case .missingProduct:
            return "myshop://product/999"
        case .reviews:
            return "myshop://product/1/reviews"
        }
    }

    package var summary: String {
        switch self {
        case .product:
            return "Product, in the Shop tab"
        case .cart:
            return "Cart, pushed over its first product"
        case .order:
            return "Order, after sign in"
        case .checkout:
            return "Checkout over the cart, after sign in"
        case .unknown:
            return "No route: stays where you are"
        case .badNumber:
            return "Not a number: stays where you are"
        case .missingProduct:
            return "A product that is gone"
        case .reviews:
            return "A feature that is turned off"
        }
    }
}
