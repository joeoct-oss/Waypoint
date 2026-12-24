//
//  AddressesView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleStore
import SwiftUI

// Account, Addresses (MA-11): the reader's saved addresses, with Add a new address below them. A
// tap edits an address, and a swipe offers Edit and Delete; Delete asks first. The screen reports
// each choice.
//
// Stand-in for Waypoint: dialogs. To port, delete `deletion` and ask the stack's router to present
// the dialog and return what the reader picked.
package struct AddressesView: View {
    package let addresses: [Address]
    package let onAddAddress: () -> Void
    package let onEdit: (Address) -> Void
    package let onDelete: (Address) -> Void

    // `var` because Delete sets the address to ask about, and the dialog clears it.
    @State private var deletion: Address?

    private var isAskingToDelete: Binding<Bool> {
        Binding(reading: deletion != nil) { isAsking in
            deletion = isAsking ? deletion : nil
        }
    }

    private var deletionTitle: String {
        "Delete \(deletion?.label ?? "this address")?"
    }

    package var body: some View {
        List {
            Section {
                ForEach(addresses) { address in
                    makeRow(for: address)
                }
                addAddressButton
            }
        }
        .exampleList()
        .confirmationDialog(
            deletionTitle,
            isPresented: isAskingToDelete,
            titleVisibility: .visible,
            presenting: deletion
        ) { address in
            makeChoices(for: address)
        } message: { address in
            Text("\(address.street). Orders already placed keep this address.")
        }
    }

    private var addAddressButton: some View {
        Button(action: onAddAddress) {
            Label("Add a new address", systemImage: "plus")
                .font(Typography.headline)
                .foregroundStyle(Palette.brand.color)
        }
        .accessibilityIdentifier(Identifiers.addAddress)
        .exampleRow()
    }

    package init(
        addresses: [Address],
        onAddAddress: @escaping () -> Void,
        onEdit: @escaping (Address) -> Void,
        onDelete: @escaping (Address) -> Void
    ) {
        self.addresses = addresses
        self.onAddAddress = onAddAddress
        self.onEdit = onEdit
        self.onDelete = onDelete
    }

    private func makeRow(for address: Address) -> some View {
        Button {
            onEdit(address)
        } label: {
            AddressRow(address: address, style: .saved)
        }
        .swipeActions { makeActions(for: address) }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(Identifiers.address(label: address.label))
        .exampleRow()
    }

    // Delete has no destructive role, which would take the row away before the reader confirmed.
    @ViewBuilder
    private func makeActions(for address: Address) -> some View {
        Button("Delete", systemImage: "trash") { deletion = address }
            .tint(Palette.error.color)
            .accessibilityIdentifier(Identifiers.deleteAddress)
        Button("Edit", systemImage: "pencil") { onEdit(address) }
            .tint(Palette.brand.color)
            .accessibilityIdentifier(Identifiers.editAddress)
    }

    @ViewBuilder
    private func makeChoices(for address: Address) -> some View {
        Button("Delete address", role: .destructive) { onDelete(address) }
            .accessibilityIdentifier(Identifiers.confirmDeleteAddress)
        Button("Cancel", role: .cancel) { }
    }
}
