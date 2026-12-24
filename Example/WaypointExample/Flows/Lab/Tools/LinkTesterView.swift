//
//  LinkTesterView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleNavigation
import SwiftUI

// The Lab's link tester (DL-01, DL-03, LK-01, LK-02): a link sent through the same inbox as one
// from outside the app. It shows the plan a link would run before it runs, and what the last link
// did when it changed nothing. Samples open with a tap, a notification's payload goes the same way,
// and a picker says what a link does while a system screen is up. A link that opens something
// leaves this screen, as it would leave any other.
package struct LinkTesterView: View {
    private static let payload = #"{"orderID": 1042}"#
    private static let brokenPayload = #"{"order": "soon"}"#

    package let links: any LinkReceiving

    // `var` because the reader types it.
    @State private var text = LinkSample.product.link

    // The steps of the typed link, or none while it leads nowhere.
    private var steps: [String] {
        guard let url = URL(string: text), case .link(let link) = LinkPattern.match(url) else {
            return []
        }
        return link.steps
    }

    package var body: some View {
        List {
            linkSection
            planSection
            samplesSection
            notificationSection
            policySection
        }
        .exampleList()
    }

    private var linkSection: some View {
        Section {
            LabeledField(
                title: "Link",
                identifier: Identifiers.linkField,
                text: $text
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .keyboardType(.URL)
            PrimaryActionButton(
                title: "Open link",
                identifier: Identifiers.linkOpen,
                action: open
            )
            refusal
        } footer: {
            Text("Send a link through the inbox, as if it came from outside the app.")
        }
    }

    @ViewBuilder
    private var refusal: some View {
        if let report = links.report, report.isRefused {
            MessageBanner(
                tone: .warning,
                title: report.title,
                detail: report.detail
            )
            .accessibilityIdentifier(Identifiers.linkRefused)
        }
    }

    @ViewBuilder
    private var planSection: some View {
        if !steps.isEmpty {
            Section("Plan, one transaction") {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    OutputText("\(index + 1)  \(step)")
                        .accessibilityIdentifier(Identifiers.linkStep(index + 1))
                }
            }
        }
    }

    private var samplesSection: some View {
        Section("Samples") {
            ForEach(LinkSample.allCases, id: \.self) { sample in
                Button {
                    pick(sample)
                } label: {
                    makeSampleRow(sample)
                }
                .accessibilityIdentifier(Identifiers.linkSample(sample))
            }
        }
    }

    private var notificationSection: some View {
        Section("Notifications") {
            Button("Tap “Order 1042 is on its way”", action: sendNotification)
                .accessibilityIdentifier(Identifiers.linkNotification)
            Button("Tap one with a broken payload", action: sendBrokenNotification)
                .accessibilityIdentifier(Identifiers.linkBrokenNotification)
        }
    }

    private var policySection: some View {
        Section("While a system screen is up") {
            Picker("A link", selection: Binding(reading: links.screenPolicy, writing: links.setScreenPolicy)) {
                ForEach(ScreenPolicy.allCases, id: \.self) { policy in
                    Text(policy.title)
                }
            }
            .accessibilityIdentifier(Identifiers.linkPolicy)
        }
    }

    package init(links: any LinkReceiving) {
        self.links = links
    }

    private func makeSampleRow(_ sample: LinkSample) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(sample.link)
                .font(Typography.code)
                .foregroundStyle(Palette.text.color)
            Text(sample.summary)
                .font(Typography.footnote)
                .foregroundStyle(Palette.textTertiary.color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func open() {
        links.receive(typed: text)
    }

    // Writes the sample in the field, so its plan shows before Open link runs it.
    private func pick(_ sample: LinkSample) {
        text = sample.link
    }

    private func sendNotification() {
        links.receive(notification: Self.payload)
    }

    private func sendBrokenNotification() {
        links.receive(notification: Self.brokenPayload)
    }
}
