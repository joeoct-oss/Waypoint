//
//  SecondaryActionButton.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI

// A screen's second action, beside or under the primary one, such as View order, or a destructive
// one, such as Delete address. From iOS 26 it is a glass capsule; earlier systems get a bordered
// one. Its text is in the brand color, or in the error color when it destroys something.
package struct SecondaryActionButton: View {
    package let title: String
    package let role: ButtonRole?
    package let identifier: String
    package let action: () -> Void

    private var tint: ColorToken {
        role == .destructive ? Palette.error : Palette.brand
    }

    package var body: some View {
        if #available(iOS 26.0, *) {
            button.buttonStyle(.glass)
        } else {
            button.buttonStyle(.bordered)
        }
    }

    private var button: some View {
        Button(role: role, action: action) {
            Text(title)
                .font(Typography.headline)
                .foregroundStyle(tint.color)
                .frame(maxWidth: .infinity)
        }
        .tint(tint.color)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
        .accessibilityIdentifier(identifier)
    }

    package init(
        title: String,
        role: ButtonRole? = nil,
        identifier: String,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.role = role
        self.identifier = identifier
        self.action = action
    }
}
