//
//  AddressDraft.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleStore
import Foundation
import Observation

// What an address form holds while the reader types: a new address, or changes to a saved one. It
// knows whether every field has text and whether anything changed, so the form can offer Save and
// ask before it drops a change.
//
// Conformances:
// - `Observable` (from `@Observable`), so the form redraws as the reader types.
@Observable
package final class AddressDraft {
    // The saved address the draft started from, or `nil` for a new one.
    private let original: Address?
    // `var` because the form's Label field writes it.
    package var label: String
    // `var` because the form's Street field writes it.
    package var street: String
    // `var` because the form's City field writes it.
    package var city: String
    // `var` because the form's Postcode field writes it.
    package var postcode: String

    private var fields: [String] {
        [
            label,
            street,
            city,
            postcode,
        ]
    }

    private var originalFields: [String] {
        [
            original?.label ?? "",
            original?.street ?? "",
            original?.city ?? "",
            original?.postcode ?? "",
        ]
    }

    package var isComplete: Bool {
        fields.allSatisfy { field in !field.trimmingCharacters(in: .whitespaces).isEmpty }
    }

    package var hasChanges: Bool {
        fields != originalFields
    }

    // The address as typed: the saved one's id, or an id of its own when it is new.
    package var address: Address {
        guard let original else {
            return Address.new(
                label: label,
                street: street,
                city: city,
                postcode: postcode
            )
        }
        return Address(
            id: original.id,
            label: label,
            street: street,
            city: city,
            postcode: postcode
        )
    }

    package init(address: Address? = nil) {
        original = address
        label = address?.label ?? ""
        street = address?.street ?? ""
        city = address?.city ?? ""
        postcode = address?.postcode ?? ""
    }
}
