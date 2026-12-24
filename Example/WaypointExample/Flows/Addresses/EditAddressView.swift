//
//  EditAddressView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleStore
import SwiftUI

// The form for a saved address (MA-11): the same fields, filled in, with Save once something
// changed. Cancel on a changed form asks before it drops the change (GD-02). The screen reports
// Save and Cancel.
package struct EditAddressView: View {
    package let draft: AddressDraft
    package let onSave: (Address) -> Void
    package let onCancel: () -> Void

    // `var` because Cancel sets it to ask, and the dialog clears it.
    @State private var isAsking = false

    private var cancelItem: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel", action: cancel)
                .accessibilityIdentifier(Identifiers.addressCancel)
        }
    }

    package var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.large) {
                AddressFields(draft: draft)
                changesChip
            }
            .padding(Spacing.large)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Palette.background.color)
        .toolbar { cancelItem }
        .bottomActionBar { saveButton }
        .confirmationDialog(
            "Discard changes?",
            isPresented: $isAsking,
            titleVisibility: .visible
        ) {
            choices
        } message: {
            Text("What you changed in this address won't be saved.")
        }
    }

    @ViewBuilder
    private var changesChip: some View {
        if draft.hasChanges {
            FactChip(text: "Unsaved changes", tone: .warning)
        }
    }

    @ViewBuilder
    private var choices: some View {
        Button("Discard", role: .destructive, action: onCancel)
            .accessibilityIdentifier(Identifiers.discardAddress)
        Button("Keep editing", role: .cancel) { }
    }

    private var saveButton: some View {
        PrimaryActionButton(
            title: "Save",
            identifier: Identifiers.saveAddress,
            action: save
        )
        .disabled(!draft.isComplete || !draft.hasChanges)
        .padding(Spacing.large)
    }

    package init(
        draft: AddressDraft,
        onSave: @escaping (Address) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.draft = draft
        self.onSave = onSave
        self.onCancel = onCancel
    }

    private func save() {
        onSave(draft.address)
    }

    private func cancel() {
        guard draft.hasChanges else {
            onCancel()
            return
        }
        isAsking = true
    }
}

// Holds the sheet around an address form while it has changes, so a swipe down can't drop them.
//
// Stand-in for Waypoint: guards. To port, delete this and register a guard that denies the
// dismiss while the draft has changes.
//
// Conformances:
// - `ViewModifier`, so the sheet's content reads the draft in a view of its own and follows it.
package struct UnsavedChangesHold: ViewModifier {
    package let draft: AddressDraft

    package init(draft: AddressDraft) {
        self.draft = draft
    }

    package func body(content: Content) -> some View {
        content.interactiveDismissDisabled(draft.hasChanges)
    }
}
