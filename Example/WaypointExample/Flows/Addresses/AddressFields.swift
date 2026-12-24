//
//  AddressFields.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI

// The four fields every address form shows, writing its draft.
package struct AddressFields: View {
    @Bindable package var draft: AddressDraft

    package var body: some View {
        VStack(alignment: .leading, spacing: Spacing.large) {
            LabeledField(
                title: "Label",
                prompt: "Home, Work, Studio",
                identifier: Identifiers.addressLabel,
                text: $draft.label
            )
            LabeledField(
                title: "Street",
                identifier: Identifiers.addressStreet,
                text: $draft.street
            )
            .textContentType(.fullStreetAddress)
            LabeledField(
                title: "City",
                identifier: Identifiers.addressCity,
                text: $draft.city
            )
            .textContentType(.addressCity)
            LabeledField(
                title: "Postcode",
                identifier: Identifiers.addressPostcode,
                text: $draft.postcode
            )
            .textContentType(.postalCode)
        }
    }
}
