//
//  AddressEditor.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleAddresses
import ExampleDesignSystem
import ExampleNavigation
import ExampleServices
import ExampleStore
import SwiftUI
import Waypoint

// Edits and deletes the reader's saved addresses for the Account tab. The form opens as a sheet the
// account's router presents, and stays open while it has changes; Save and Cancel close it, and the
// path under it never changes. Deleting an address stays on Addresses and says so in a toast.
package final class AddressEditor {
    private let addressBook: AddressBook
    private let toaster: Toaster
    private let factory: AccountFactory
    // The form's sheet, kept until it has slid away so it still draws meanwhile.
    private let sheet: PresentedSheet<AddressDraft>

    package var addresses: [Address] {
        addressBook.addresses
    }

    // The draft of the address being edited, or `nil` when no form is open.
    package var draft: AddressDraft? {
        sheet.sheet
    }

    package init(
        dependencies: AccountDependencies,
        factory: AccountFactory
    ) {
        addressBook = dependencies.addresses
        toaster = dependencies.toaster
        self.factory = factory
        sheet = PresentedSheet()
    }

    // Whether the form is open over `router`'s stack.
    package func isShowing(over router: StackRouter) -> Bool {
        sheet.isShowing(over: router)
    }

    // Opens the form for a saved address as a sheet over `router`'s stack.
    package func showForm(
        for address: Address,
        over router: StackRouter
    ) {
        router.present(EditAddressRoute(addressID: address.id), style: AppSheets.large)
        sheet.keep(AddressDraft(address: address), presentedBy: router)
    }

    package func save(
        _ address: Address,
        over router: StackRouter
    ) {
        addressBook.update(address)
        router.dismiss()
    }

    // Deletes a saved address, once the reader confirmed it.
    package func delete(_ address: Address) {
        addressBook.delete(address)
        let toast = ToastContent(
            title: "\(address.label) deleted",
            outcome: "stayed on addresses · path unchanged"
        )
        toaster.show(toast)
    }

    // Drops the form's router once the sheet has gone.
    package func release() {
        sheet.release()
    }

    // The form in the sheet, held open while it has changes.
    @ViewBuilder
    package func makeFormFlow(over router: StackRouter) -> some View {
        if let sheetRouter = sheet.router, let draft {
            WaypointStack(sheetRouter) {
                makeForm(for: draft, over: router)
                    .screenChrome(
                        title: EditAddressRoute.screenName,
                        kind: nil,
                        router: sheetRouter,
                        route: nil
                    )
            }
            .sheetOptions(sheet.options)
            .modifier(UnsavedChangesHold(draft: draft))
        }
    }

    private func makeForm(
        for draft: AddressDraft,
        over router: StackRouter
    ) -> EditAddressView {
        factory.makeEditAddress(
            draft: draft,
            onSave: { address in self.save(address, over: router) },
            onCancel: { router.dismiss() }
        )
    }
}
