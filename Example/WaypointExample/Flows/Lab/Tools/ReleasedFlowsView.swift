//
//  ReleasedFlowsView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleServices
import SwiftUI

// The Lab's released flows (DB-05): each flow the reader closed, and whether it went away. One that
// is still alive two seconds later is a leak, named with what holds it when that is known. The
// sample keeps a flow on purpose, so the reader sees what a leak looks like.
package struct ReleasedFlowsView: View {
    package let flowWatch: FlowWatch

    package var body: some View {
        List {
            leakSection
            flowsSection
            actionsSection
        }
        .exampleList()
    }

    private var leaks: [WatchedFlow] {
        flowWatch.flows.filter { flow in flow.state == .alive }
    }

    @ViewBuilder
    private var leakSection: some View {
        if let leak = leaks.first {
            Section {
                MessageBanner(
                    tone: .error,
                    title: "\(leak.name) was not released",
                    detail: "Something still holds it, often a closure that captures self."
                )
                .accessibilityIdentifier(Identifiers.flowAlive)
                if let holder = leak.holder {
                    LabeledContent("Held by", value: holder)
                    Text("Fix: capture [weak self]")
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.textSecondary.color)
                }
            }
        }
    }

    private var flowsSection: some View {
        Section("Closed flows") {
            if flowWatch.flows.isEmpty {
                Text("Close a sheet or a demo, then come back")
                    .foregroundStyle(Palette.textSecondary.color)
            }
            ForEach(flowWatch.flows) { flow in
                makeRow(for: flow)
            }
        }
    }

    private var actionsSection: some View {
        Section {
            Button("Check now", action: flowWatch.checkNow)
                .accessibilityIdentifier(Identifiers.flowsCheck)
            Button(flowWatch.isKeepingSample ? "Release the sample flow" : "Keep a sample flow", action: switchSample)
                .accessibilityIdentifier(Identifiers.flowsSample)
        } footer: {
            Text("Debug builds only.")
        }
    }

    package init(flowWatch: FlowWatch) {
        self.flowWatch = flowWatch
    }

    private func makeRow(for flow: WatchedFlow) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(flow.name)
                    .font(Typography.code)
                    .foregroundStyle(Palette.text.color)
                Text(flow.closed, format: .dateTime.hour().minute().second())
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.textTertiary.color)
            }
            Spacer()
            FactChip(text: flow.state.title, tone: flow.state.tone)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(Identifiers.flowReleased)
    }

    private func switchSample() {
        if flowWatch.isKeepingSample {
            flowWatch.releaseSample()
        } else {
            flowWatch.keepSample()
        }
    }
}

extension WatchedFlow.WatchState {
    fileprivate var title: String {
        switch self {
        case .checking:
            return "checking"
        case .released:
            return "released"
        case .alive:
            return "still alive"
        }
    }

    fileprivate var tone: MessageTone {
        switch self {
        case .checking:
            return .info
        case .released:
            return .success
        case .alive:
            return .error
        }
    }
}
