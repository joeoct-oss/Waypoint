//
//  LabCapabilityView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI

// One capability of the Navigation Lab: its demos, each with where the shop does the same, and
// whether it runs in the kind the switch picks. A demo marked Soon can't be run. Once a demo has
// closed, a panel over the list says what it did. The screen only reports the taps.
package struct LabCapabilityView: View {
    package let capability: LabCapability
    package let demos: LabDemoCoordinator
    package let onRun: (LabExample) -> Void
    package let onShowLog: () -> Void

    package var body: some View {
        List {
            finishedSection
            Section {
                KindPicker(kind: demos.kind, onSelect: demos.setKind)
            } footer: {
                Text("Every demo follows this switch, and names where the shop does the same.")
            }
            Section("Demos") {
                ForEach(capability.examples, id: \.self) { example in
                    makeRow(for: example)
                }
            }
        }
        .exampleList()
    }

    @ViewBuilder
    private var finishedSection: some View {
        if let run = demos.finishedRun, run.example.capability == capability {
            Section {
                LabFinishedPanel(
                    title: run.example.title,
                    lines: demos.lines(of: run),
                    onShowLog: onShowLog
                )
            }
        }
    }

    package init(
        capability: LabCapability,
        demos: LabDemoCoordinator,
        onRun: @escaping (LabExample) -> Void,
        onShowLog: @escaping () -> Void
    ) {
        self.capability = capability
        self.demos = demos
        self.onRun = onRun
        self.onShowLog = onShowLog
    }

    private func makeRow(for example: LabExample) -> some View {
        let isReady = example.isReady(in: demos.kind)
        return Button {
            onRun(example)
        } label: {
            HStack(spacing: Spacing.medium) {
                makeTitles(for: example)
                FactChip(
                    text: isReady ? "Ready" : "Soon",
                    tone: isReady ? .success : .warning
                )
            }
        }
        .disabled(!isReady)
        .accessibilityIdentifier(Identifiers.labExample(example))
        .exampleRow()
    }

    private func makeTitles(for example: LabExample) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(example.title)
                .font(Typography.headline)
                .foregroundStyle(Palette.text.color)
            Text("In the shop: \(example.shopEntry)")
                .font(Typography.footnote)
                .foregroundStyle(Palette.textTertiary.color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// What a finished demo did: its newest calls as the event log shows them, and a way to the log.
package struct LabFinishedPanel: View {
    package let title: String
    package let lines: [String]
    package let onShowLog: () -> Void

    package var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            MessageBanner(
                tone: .success,
                title: "Demo finished: \(title)"
            )
            .accessibilityIdentifier(Identifiers.labFinished)
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                OutputText(line)
            }
            Button("Event log", systemImage: "list.bullet.rectangle", action: onShowLog)
                .buttonStyle(.borderless)
                .accessibilityIdentifier(Identifiers.labFinishedLog)
        }
        .padding(.vertical, Spacing.small)
    }
}
