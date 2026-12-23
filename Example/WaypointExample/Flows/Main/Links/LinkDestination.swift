//
//  LinkDestination.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleNavigation
import ExampleStore

// What a link opens, found in the shop's own data.
enum LinkTarget {
    case product(Product)
    case cart
    case order(Order)
    case checkout
}

// Where the link inbox sends its links: the main tabs, or a test's own.
//
// Conformances:
// - `AnyObject`, so the inbox can hold it without keeping it alive.
protocol LinkDestination: AnyObject {
    // Whether a screen the router didn't present is up.
    var isCovered: Bool { get }

    // Closes that screen.
    func uncover()

    // Runs `action` once no such screen is up.
    func whenUncovered(_ action: @escaping () -> Void)

    // Asks a guest to sign in, then runs `action`, or `onCancel` if they don't.
    func signIn(
        for reason: SignInReason,
        then action: @escaping () -> Void,
        onCancel: @escaping () -> Void
    )

    // Opens `target` in one change, and says what changed.
    func open(_ target: LinkTarget) -> String
}
