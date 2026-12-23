//
//  ForgotPasswordView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI

// Reset password, as a sheet over Sign in: an email field and Send link. Send link reports the
// email to the accounts coordinator, which asks the auth service to send the link, and turns the
// sheet into its Link sent state. Done there (or Cancel before sending) reports to the coordinator,
// which closes the sheet.
package struct ForgotPasswordView: View {
    package let onSend: (String) -> Void
    package let onDone: () -> Void
    package let onCancel: () -> Void

    @State private var email = ""
    @State private var isSent = false

    package var body: some View {
        content
            .navigationTitle(isSent ? "Link sent" : "Reset password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarItems }
    }

    @ViewBuilder
    private var content: some View {
        if isSent {
            sentMessage
        } else {
            emailForm
        }
    }

    private var emailForm: some View {
        Form {
            Section {
                TextField("Email", text: $email)
                    .textContentType(.username)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
            } footer: {
                Text("We'll email you a link to choose a new password.")
            }
        }
    }

    private var sentMessage: some View {
        StatusView(
            symbolName: "envelope.badge",
            title: "Check your email",
            message: "Open the link we sent to choose a new password."
        )
        .accessibilityIdentifier(Identifiers.resetSent)
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        if isSent {
            ToolbarItem(placement: .confirmationAction) {
                doneButton
            }
        } else {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", action: onCancel)
            }
            ToolbarItem(placement: .confirmationAction) {
                sendButton
            }
        }
    }

    private var doneButton: some View {
        Button("Done", action: onDone)
            .accessibilityIdentifier(Identifiers.resetDone)
    }

    private var sendButton: some View {
        Button("Send link", action: send)
            .accessibilityIdentifier(Identifiers.resetSend)
    }

    private func send() {
        onSend(email)
        isSent = true
    }
}
