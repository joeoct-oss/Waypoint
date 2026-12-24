//
//  RootSwitchSheets.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI

// The details in a sheet over the demo's tabs, with the button that ends the session under the
// reader (LG-04).
//
// Stand-in for Waypoint: alerts. To port, delete `hasSessionExpired` and ask the sheet's router to
// present the alert.
package struct RootSwitchDetailsView: View {
    @Bindable package var demo: RootSwitchCoordinator

    package var body: some View {
        LabDetailsView {
            Button("End the session now", role: .destructive, action: demo.expireSession)
                .accessibilityIdentifier(Identifiers.rootExpire)
        }
        .alert("Session expired", isPresented: $demo.hasSessionExpired) {
            Button("Sign in", action: demo.signInAgain)
        } message: {
            Text("Sign in again to continue. The demo closes this sheet and shows the login.")
        }
    }
}

// What's new (TX-03), which Waypoint queued while the tabs changed.
package struct WhatsNewView: View {
    package let onContinue: () -> Void

    package var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.large) {
                Text("What's new")
                    .font(Typography.display)
                    .foregroundStyle(Palette.text.color)
                MessageBanner(
                    tone: .info,
                    title: "Queued during the change",
                    detail: "This was presented while the tabs still changed. It ran right after, in order."
                )
                LabNote(
                    title: "Wish lists",
                    detail: "Save products for later."
                )
                LabNote(
                    title: "Order updates",
                    detail: "Know when your order ships."
                )
            }
            .padding(Spacing.large)
        }
        .background(Palette.background.color)
        .bottomActionBar { continueButton }
    }

    private var continueButton: some View {
        PrimaryActionButton(
            title: "Continue",
            identifier: Identifiers.whatsNewContinue,
            action: onContinue
        )
        .padding(Spacing.large)
    }
}
