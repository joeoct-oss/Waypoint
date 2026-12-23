//
//  DialogDemoView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI

// The Lab's alert demos: a button that asks, and what the reader answered under it. Unsaved changes
// asks in a dialog from the bottom, as Cancel on a changed address does; the others in an alert.
//
// Stand-in for Waypoint: alerts and dialogs. To port, delete `isAsking` and ask the stack's router
// to present the question and return the answer.
struct DialogDemoView: View {
    let dialog: LabDialog
    let onClose: () -> Void

    // `var` because the button sets it to ask, and the answer clears it.
    @State private var isAsking = false
    // `var` because each answer replaces it.
    @State private var answer: String?

    private var asksInAlert: Binding<Bool> {
        Binding(reading: isAsking && dialog != .unsavedChanges) { isShown in
            isAsking = isShown
        }
    }

    private var asksInDialog: Binding<Bool> {
        Binding(reading: isAsking && dialog == .unsavedChanges) { isShown in
            isAsking = isShown
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    askButton
                } footer: {
                    Text(dialog.summary)
                }
                answerSection
            }
            .exampleList()
            .navigationTitle(dialog.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { DemoCloseItem(onClose: onClose) }
        }
        .alert(dialog.question, isPresented: asksInAlert) { answers }
    }

    private var askButton: some View {
        Button(dialog.trigger, action: ask)
            .accessibilityIdentifier(Identifiers.dialogAsk)
            .confirmationDialog(
                dialog.question,
                isPresented: asksInDialog,
                titleVisibility: .visible
            ) {
                answers
            }
    }

    @ViewBuilder
    private var answerSection: some View {
        if let answer {
            Section("The answer") {
                OutputText(answer)
                    .accessibilityIdentifier(Identifiers.dialogResult)
            }
        }
    }

    @ViewBuilder
    private var answers: some View {
        Button(dialog.action, role: dialog.isDestructive ? .destructive : nil) {
            answer = dialog.action
        }
        Button(dialog.refusal, role: .cancel) {
            answer = dialog.refusal
        }
    }

    private func ask() {
        isAsking = true
    }
}
