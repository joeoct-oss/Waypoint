//
//  JourneyView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleServices
import SwiftUI

// The Lab's journey (AN-01, AN-02), what an analytics tool would get: each screen the reader saw,
// newest first, with the one before it and what brought it, or how often each flow started,
// finished and was cancelled. Route values never show.
package struct JourneyView: View {
    package let journey: Journey

    // `var` because the picker changes it.
    @State private var part = JourneyPart.screens

    package var body: some View {
        List {
            Section {
                Picker("Show", selection: $part) {
                    ForEach(JourneyPart.allCases, id: \.self) { part in
                        Text(part.rawValue)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier(Identifiers.journeyPicker)
            }
            partSection
            noteSection
        }
        .exampleList()
    }

    @ViewBuilder
    private var partSection: some View {
        switch part {
        case .screens:
            screensSection
        case .flows:
            flowsSection
        }
    }

    private var screensSection: some View {
        Section {
            ForEach(journey.views) { view in
                makeRow(for: view)
            }
        }
    }

    private var flowsSection: some View {
        Section {
            ForEach(journey.flows) { flow in
                makeRow(for: flow)
            }
        }
    }

    private var noteSection: some View {
        Section {
            MessageBanner(
                tone: .info,
                title: "From router state",
                detail: "Each real change counts once. Route values stay private, and a swipe down counts as "
                    + "cancelled. Debug builds only."
            )
        }
    }

    package init(journey: Journey) {
        self.journey = journey
    }

    private func makeRow(for view: ScreenView) -> some View {
        VStack(alignment: .leading, spacing: Spacing.extraSmall) {
            HStack {
                Text(view.screen)
                    .font(Typography.code)
                    .foregroundStyle(Palette.text.color)
                Spacer()
                FactChip(text: view.origin, tone: .info)
                Text(view.date, format: .dateTime.hour().minute().second())
                    .font(Typography.label)
                    .foregroundStyle(Palette.textTertiary.color)
            }
            Text(view.previous.map { previous in "from \(previous)" } ?? "from launch")
                .font(Typography.footnote)
                .foregroundStyle(Palette.textSecondary.color)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(Identifiers.journeyScreen)
    }

    private func makeRow(for flow: FlowCount) -> some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            Text(flow.name)
                .font(Typography.code)
                .foregroundStyle(Palette.text.color)
            HStack(spacing: Spacing.small) {
                FactChip(text: "\(flow.started) started", tone: .info)
                FactChip(text: "\(flow.finished) finished", tone: .success)
                FactChip(text: "\(flow.cancelled) cancelled", tone: .warning)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(Identifiers.journeyFlow)
    }
}

// The two halves of the journey screen.
//
// Conformances:
// - `String` raw values, the picker's titles.
// - `CaseIterable`, so the picker lists both.
private enum JourneyPart: String, CaseIterable {
    case screens = "Screens"
    case flows = "Flows"
}
