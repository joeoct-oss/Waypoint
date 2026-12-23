//
//  AddAddressView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleStore
import SwiftUI

// The new-address form: Label, Street, City and Postcode, then Save address once every field has
// text. In checkout it also asks whether to save the address for next time; in Account, saving is
// the point, so it doesn't ask. The screen reports the address and the choice.
package struct AddAddressView: View {
    package let asksToKeep: Bool
    package let onSave: (Address, Bool) -> Void

    package init(
        asksToKeep: Bool,
        onSave: @escaping (Address, Bool) -> Void
    ) {
        self.asksToKeep = asksToKeep
        self.onSave = onSave
    }

    @State private var label = ""
    @State private var street = ""
    @State private var city = ""
    @State private var postcode = ""
    @State private var keepsForNextTime = true

    private var isComplete: Bool {
        let fields = [
            label,
            street,
            city,
            postcode,
        ]
        return fields.allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    }

    package var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.large) {
                fields
                keepChoice
            }
            .padding(Spacing.large)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Palette.background.color)
        .bottomActionBar { saveButton }
    }

    @ViewBuilder
    private var fields: some View {
        LabeledField(
            title: "Label",
            prompt: "Home, Work, Studio",
            identifier: Identifiers.addressLabel,
            text: $label
        )
        LabeledField(
            title: "Street",
            identifier: Identifiers.addressStreet,
            text: $street
        )
        .textContentType(.fullStreetAddress)
        LabeledField(
            title: "City",
            identifier: Identifiers.addressCity,
            text: $city
        )
        .textContentType(.addressCity)
        LabeledField(
            title: "Postcode",
            identifier: Identifiers.addressPostcode,
            text: $postcode
        )
        .textContentType(.postalCode)
    }

    @ViewBuilder
    private var keepChoice: some View {
        if asksToKeep {
            Toggle("Save for next time", isOn: $keepsForNextTime)
                .tint(Palette.success.color)
                .padding(.vertical, Spacing.medium)
                .rowsCard()
                .accessibilityIdentifier(Identifiers.addressKeep)
        }
    }

    private var saveButton: some View {
        PrimaryActionButton(
            title: "Save address",
            identifier: Identifiers.saveAddress,
            action: save
        )
        .disabled(!isComplete)
        .padding(Spacing.large)
    }

    private func save() {
        let address = Address.new(
            label: label,
            street: street,
            city: city,
            postcode: postcode
        )
        onSave(address, keepsForNextTime || !asksToKeep)
    }
}
