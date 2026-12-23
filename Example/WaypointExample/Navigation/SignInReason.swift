//
//  SignInReason.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// Why the accounts sheet opened (AU-02): the action the account gate holds, or `account` when the
// reader tapped Sign in on Account and nothing is held. The sheet's first line says it, and once
// the reader signs in, the "Signed in as" toast says the action carries on.
//
// Conformances:
// - `Equatable`, so two reasons can be compared, a waiting order's number included.
package nonisolated enum SignInReason: Equatable {
    case checkout
    case save
    case orders
    case wishlist
    case addresses
    case account
    // A link to an order, or to checkout, that waits until the reader signed in (DL-02).
    case waitingOrder(Int)
    case waitingCheckout
    // The server ended the session while the reader used it (AU-08).
    case expiredSession

    package var line: String {
        switch self {
        case .checkout:
            return "Sign in to check out. Your cart stays as it is."
        case .save:
            return "Sign in to save products to your wish list."
        case .orders:
            return "Sign in to see your orders."
        case .wishlist:
            return "Sign in to see your wish list."
        case .addresses:
            return "Sign in to see your saved addresses."
        case .account:
            return "Sign in to see your orders, addresses and wish list."
        case .waitingOrder(let id):
            return "A link is waiting. Sign in to open order \(id), or cancel to drop the link."
        case .waitingCheckout:
            return "A link is waiting. Sign in to check out, or cancel to drop the link."
        case .expiredSession:
            return "Your session ended. Sign in to carry on where you were."
        }
    }

    // What the toast says carries on after sign in, or `nil` when nothing was held.
    package var resumedAction: String? {
        switch self {
        case .checkout:
            return "Carrying on to checkout"
        case .save:
            return "Saving the product"
        case .orders:
            return "Opening your orders"
        case .wishlist:
            return "Opening your wish list"
        case .addresses:
            return "Opening your addresses"
        case .account:
            return nil
        case .waitingOrder(let id):
            return "Opening order \(id)"
        case .waitingCheckout:
            return "Opening checkout"
        case .expiredSession:
            return "Nothing was closed or reset. The request that failed ran again."
        }
    }

    // The toast's title once `name` signed in.
    package func signedInTitle(name: String) -> String {
        self == .expiredSession ? "Signed in again" : "Signed in as \(name)"
    }
}
