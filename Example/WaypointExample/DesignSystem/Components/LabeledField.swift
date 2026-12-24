//
//  LabeledField.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI

// A text field with its name over it, on the surface color with a hairline border that turns to
// the brand color while the reader types. The identifier goes on the field itself, and VoiceOver
// reads the name as the field's label.
package struct LabeledField: View {
    package let title: String
    package let prompt: String?
    package let identifier: String
    // Whether the field hides what the reader types, as a password.
    package let isSecure: Bool
    @Binding package var text: String
    // `var` because SwiftUI moves focus in and out of the field.
    @FocusState private var isFocused: Bool

    private var promptText: Text? {
        prompt.map { line in Text(line) }
    }

    private var borderColor: Color {
        isFocused ? Palette.brand.color : Palette.line.color
    }

    package var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            Text(title)
                .capsLabel()
                .accessibilityHidden(true)
            field
        }
    }

    private var field: some View {
        input
            .font(Typography.body)
            .foregroundStyle(Palette.text.color)
            .focused($isFocused)
            .padding(.horizontal, Spacing.large)
            .frame(minHeight: Size.field)
            .background(Palette.surface.color, in: RoundedRectangle(cornerRadius: Radius.field))
            .overlay(border)
            .accessibilityIdentifier(identifier)
    }

    @ViewBuilder
    private var input: some View {
        if isSecure {
            SecureField(title, text: $text, prompt: promptText)
        } else {
            TextField(title, text: $text, prompt: promptText)
        }
    }

    private var border: some View {
        RoundedRectangle(cornerRadius: Radius.field)
            .strokeBorder(borderColor)
            .allowsHitTesting(false)
    }

    package init(
        title: String,
        prompt: String? = nil,
        identifier: String,
        isSecure: Bool = false,
        text: Binding<String>
    ) {
        self.title = title
        self.prompt = prompt
        self.identifier = identifier
        self.isSecure = isSecure
        _text = text
    }
}
