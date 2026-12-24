//
//  LeaveCheckoutItem.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import SwiftUI

// Close on a checkout step past the first one, which asks before it leaves, since the reader has
// made choices by then. Leaving keeps the cart.
//
// Stand-in for Waypoint: dialogs. To port, delete the state and ask the checkout's router to
// present the dialog and return what the reader picked.
//
// Conformances:
// - `ViewModifier`, so `leaveCheckoutItem(onLeave:)` can add it to any step.
package struct LeaveCheckoutItem: ViewModifier {
    package let onLeave: () -> Void

    // `var` because Close sets it to ask, and the dialog clears it.
    @State private var isAsking = false

    private var closeItem: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button("Close", systemImage: "xmark", action: ask)
                .accessibilityIdentifier(Identifiers.closeCheckout)
        }
    }

    @ViewBuilder
    private var choices: some View {
        Button("Leave checkout", role: .destructive, action: onLeave)
            .accessibilityIdentifier(Identifiers.leaveCheckout)
        Button("Keep going", role: .cancel) { }
    }

    package func body(content: Content) -> some View {
        content
            .toolbar { closeItem }
            .confirmationDialog(
                "Leave checkout?",
                isPresented: $isAsking,
                titleVisibility: .visible
            ) {
                choices
            } message: {
                Text("Your cart stays as it is. You can start checkout again from Cart.")
            }
    }

    private func ask() {
        isAsking = true
    }
}

extension View {
    package func leaveCheckoutItem(onLeave: @escaping () -> Void) -> some View {
        modifier(LeaveCheckoutItem(onLeave: onLeave))
    }
}
