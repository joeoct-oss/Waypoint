//
//  LabView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI

// The Navigation Lab (HB-03): the switch between SwiftUI and UIKit demos, one row per capability
// with how many demos it has, one row per story of the Views and view models epic, then the Lab
// tools (the navigation tree and the event log, with its count). The screen reports the capability,
// story or tool the reader picks, and the account coordinator opens it. The bar already shows the
// Lab's name, so the list's header shows only its slogan.
package struct LabView: View {
    package let demos: LabDemoCoordinator
    package let onSelectCapability: (LabCapability) -> Void
    package let onSelectStory: (ViewModelStory) -> Void
    package let eventCount: Int
    package let onSelectTool: (LabTool) -> Void

    package init(
        demos: LabDemoCoordinator,
        onSelectCapability: @escaping (LabCapability) -> Void,
        onSelectStory: @escaping (ViewModelStory) -> Void,
        eventCount: Int,
        onSelectTool: @escaping (LabTool) -> Void
    ) {
        self.demos = demos
        self.onSelectCapability = onSelectCapability
        self.onSelectStory = onSelectStory
        self.eventCount = eventCount
        self.onSelectTool = onSelectTool
    }

    package var body: some View {
        List {
            Section {
                KindPicker(kind: demos.kind, onSelect: demos.setKind)
            } header: {
                header
            }
            Section("Capabilities") {
                ForEach(LabCapability.allCases, id: \.self) { capability in
                    makeCapabilityRow(for: capability)
                }
            }
            Section("Views and view models") {
                ForEach(ViewModelStory.allCases, id: \.self) { story in
                    makeStoryRow(for: story)
                }
            }
            Section("Lab tools") {
                ForEach(LabTool.allCases, id: \.self) { tool in
                    makeToolRow(for: tool)
                }
            }
        }
        .exampleList()
        .accessibilityIdentifier(Identifiers.lab)
    }

    private var header: some View {
        slogan
            .textCase(nil)
            .padding(.bottom, Spacing.small)
            .accessibilityElement(children: .combine)
    }

    private var slogan: some View {
        VStack(alignment: .leading, spacing: Spacing.extraSmall) {
            HStack(spacing: Spacing.extraSmall) {
                Text("Find any use case")
                    .foregroundStyle(Palette.textSecondary.color)
                Text("and run it.")
                    .fontWeight(.semibold)
                    .foregroundStyle(Palette.accent.color)
            }
            Text("Know every route.")
                .fontWeight(.semibold)
                .foregroundStyle(Palette.brand.color)
        }
        .font(Typography.callout)
    }

    private func makeCapabilityRow(for capability: LabCapability) -> some View {
        Button {
            onSelectCapability(capability)
        } label: {
            IconRow(
                symbolName: capability.symbolName,
                tint: Palette.brand,
                fill: Palette.brandSubtle,
                title: capability.title,
                detail: capability.summary
            ) {
                Text(capability.examples.count, format: .number)
                    .font(Typography.label)
                    .foregroundStyle(Palette.textTertiary.color)
            }
        }
        .foregroundStyle(Palette.text.color)
        .accessibilityIdentifier(Identifiers.labCapability(capability))
        .exampleRow()
    }

    private func makeStoryRow(for story: ViewModelStory) -> some View {
        Button {
            onSelectStory(story)
        } label: {
            IconRow(
                symbolName: story.symbolName,
                tint: Palette.brand,
                fill: Palette.brandSubtle,
                title: "\(story.code) \(story.title)",
                detail: story.summary
            )
        }
        .foregroundStyle(Palette.text.color)
        .accessibilityIdentifier(Identifiers.labStory(story))
        .exampleRow()
    }

    private func makeToolRow(for tool: LabTool) -> some View {
        Button {
            onSelectTool(tool)
        } label: {
            IconRow(
                symbolName: tool.symbolName,
                tint: Palette.accent,
                fill: Palette.accentSubtle,
                title: tool.title,
                detail: tool.summary
            ) {
                toolCount(for: tool)
            }
        }
        .foregroundStyle(Palette.text.color)
        .accessibilityIdentifier(Identifiers.labTool(tool))
        .exampleRow()
    }

    @ViewBuilder
    private func toolCount(for tool: LabTool) -> some View {
        if tool == .eventLog, eventCount > 0 {
            Text(eventCount, format: .number)
                .font(Typography.label)
                .foregroundStyle(Palette.textTertiary.color)
        }
    }
}
