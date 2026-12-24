//
//  CheckoutCover.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import SwiftUI
import Waypoint

// The full-screen checkout. `MainTabView` gives it to the stack around the tabs, like every tab's
// presentations, since one on a tab's root doesn't show under a pushed screen. Checkout shows the
// account gate's notice too, since its cover hides the one over the tabs.
//
// Stand-in for Waypoint: drawn presentations. To port, delete this once Waypoint draws what the
// cart's router presents.
//
// Conformances:
// - `ViewModifier`, so `MainTabView` gives it to the stack.
package struct CheckoutCover: ViewModifier {
    package let cart: CartCoordinator

    package init(
        cart: CartCoordinator
    ) {
        self.cart = cart
    }

    package func body(content: Content) -> some View {
        content.fullScreenCover(
            isPresented: Binding(reading: cart.isCheckingOut, writing: cart.syncCheckout),
            onDismiss: cart.releaseCheckout
        ) {
            cart.makeCheckoutFlow()
                .noticeOverlay(cart.accountNotice)
        }
    }
}
