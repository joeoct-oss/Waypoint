//
//  RowButton.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI

// A button that opens a screen, such as a product's row. When the reader comes back, VoiceOver's
// focus returns to the row they opened, rather than to the top of the screen (AX-01).
//
// Stand-in for Waypoint: focus after going back. To port, use a plain `Button` once Waypoint
// returns the focus itself.
//
// Conformances:
// - `Label: View`: what the button shows.
package struct RowButton<Label: View>: View {
    package let onOpen: () -> Void
    private let label: Label

    // `var` because a tap sets it, and coming back clears it.
    @State private var hasOpened = false
    // `var` because coming back sets it, and VoiceOver moves it.
    @AccessibilityFocusState private var isFocused: Bool

    package var body: some View {
        Button(action: open) {
            label
        }
        .accessibilityFocused($isFocused)
        .onAppear(perform: returnFocus)
    }

    package init(
        onOpen: @escaping () -> Void,
        @ViewBuilder label: () -> Label
    ) {
        self.onOpen = onOpen
        self.label = label()
    }

    private func open() {
        hasOpened = true
        onOpen()
    }

    private func returnFocus() {
        guard hasOpened else {
            return
        }
        hasOpened = false
        isFocused = true
    }
}
