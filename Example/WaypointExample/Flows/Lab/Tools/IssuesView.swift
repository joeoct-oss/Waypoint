//
//  IssuesView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleServices
import SwiftUI
import UIKit

// The Lab's issues (DB-04): each call that failed or was recovered since launch, newest first, with
// what went wrong and the file and line that made it, and what the app found wrong with its routes
// when it started. Copy puts them on the pasteboard for a bug report.
package struct IssuesView: View {
    private static let outcomes: Set<EventOutcome> = [
        .recovered,
        .failed,
    ]

    package let events: EventLog
    package let launchChecks: [String]

    private var issues: [EventLogEntry] {
        events.entries.filter { entry in Self.outcomes.contains(entry.outcome) }
    }

    private var copiedText: String {
        (launchChecks + issues.map(\.sharedLine)).joined(separator: "\n")
    }

    package var body: some View {
        List {
            launchSection
            issuesSection
        }
        .exampleList()
        .toolbar { copyItem }
    }

    private var launchSection: some View {
        Section("Launch checks") {
            if launchChecks.isEmpty {
                MessageBanner(
                    tone: .success,
                    title: "No problems at launch",
                    detail: "Every route has one key, and no two routes claim the same one."
                )
                .accessibilityIdentifier(Identifiers.launchChecks)
            } else {
                ForEach(launchChecks, id: \.self) { problem in
                    MessageBanner(tone: .error, title: problem)
                }
            }
        }
    }

    private var issuesSection: some View {
        Section("Since launch") {
            if issues.isEmpty {
                Text("No call failed or was recovered")
                    .foregroundStyle(Palette.textSecondary.color)
            }
            ForEach(issues) { issue in
                EventLogRow(entry: issue)
            }
        }
    }

    private var copyItem: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button("Copy as text", systemImage: "doc.on.doc", action: copyIssues)
                .accessibilityIdentifier(Identifiers.issuesCopy)
        }
    }

    package init(
        events: EventLog,
        launchChecks: [String]
    ) {
        self.events = events
        self.launchChecks = launchChecks
    }

    private func copyIssues() {
        UIPasteboard.general.string = copiedText
    }
}
