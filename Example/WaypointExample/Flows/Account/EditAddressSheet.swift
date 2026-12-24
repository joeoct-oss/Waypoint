//
//  EditAddressSheet.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import SwiftUI
import Waypoint

// The sheet with a saved address's form. `MainTabView` gives it to the stack around the tabs, like
// every tab's presentations, since Addresses is a pushed screen.
//
// Stand-in for Waypoint: drawn presentations. To port, delete this once Waypoint draws what the
// account's router presents.
//
// Conformances:
// - `ViewModifier`, so `MainTabView` gives it to the stack.
package struct EditAddressSheet: ViewModifier {
    package let account: AccountCoordinator

    private var isShowing: Bool {
        account.addressEditor.isShowing(over: account.router)
    }

    package init(account: AccountCoordinator) {
        self.account = account
    }

    package func body(content: Content) -> some View {
        content.sheet(
            isPresented: Binding(reading: isShowing, writing: sync),
            onDismiss: account.addressEditor.release
        ) {
            account.addressEditor.makeFormFlow(over: account.router)
        }
    }

    // Takes the system's own dismissal of the form, a swipe down.
    private func sync(_ isShowing: Bool) {
        guard !isShowing else {
            return
        }
        account.router.dismiss()
    }
}
