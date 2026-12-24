//
//  MainCoordinator+Places.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCart
import ExampleNavigation
import Waypoint

// Brings the main tabs back to a saved place.
extension MainCoordinator {
    // One transaction selects the tab, sets its whole path and, when it was open, presents checkout
    // over it. Checkout needs an account and a cart, so without either it stays closed.
    // Returns whether checkout opened.
    func restore(
        tab: MainTab,
        path: [AnyRoute],
        opensCheckout: Bool
    ) -> Bool {
        let presentsCheckout = opensCheckout && cart.canCheckOut
        router.transaction { tabs in
            tabs.select(tab)
            tabs.router(for: tab).setPath {
                for route in path {
                    route
                }
            }
            if presentsCheckout {
                tabs.router(for: tab).present(CheckoutRoute(), style: .fullScreenCover)
            }
        }
        if presentsCheckout {
            cart.startPresentedCheckout()
        }
        return presentsCheckout
    }
}
