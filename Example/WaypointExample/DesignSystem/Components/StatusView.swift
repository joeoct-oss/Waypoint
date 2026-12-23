//
//  StatusView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI

// A screen, or a part of one, with nothing to list: empty, failed or finished. An icon, a title, a
// line that says what to do, and an optional button that does it.
package struct StatusView: View {
    package let symbolName: String
    package let title: String
    package let message: String
    package let action: StatusAction?

    package var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: symbolName)
        } description: {
            Text(message)
        } actions: {
            actionButton
        }
        // Contains its children, so the button keeps its own identifier.
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private var actionButton: some View {
        if let action {
            Button(action.title, action: action.onSelect)
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .tint(Palette.brand.color)
                .foregroundStyle(Palette.onBrand.color)
                .accessibilityIdentifier(action.identifier)
        }
    }

    package init(
        symbolName: String,
        title: String,
        message: String,
        action: StatusAction? = nil
    ) {
        self.symbolName = symbolName
        self.title = title
        self.message = message
        self.action = action
    }
}

// The one thing a status screen offers to do, such as Browse the shop or Try again.
package struct StatusAction {
    package let title: String
    package let identifier: String
    package let onSelect: () -> Void

    package init(
        title: String,
        identifier: String,
        onSelect: @escaping () -> Void
    ) {
        self.title = title
        self.identifier = identifier
        self.onSelect = onSelect
    }
}
