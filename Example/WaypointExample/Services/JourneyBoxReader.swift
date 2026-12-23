//
//  JourneyBoxReader.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import Foundation
import WaypointCore

// What one change did to the reader's journey.
//
// Conformances:
// - `Equatable`, so two changes can be compared.
package nonisolated struct JourneyChange: Equatable {
    // The screen it showed, or `nil` when it changed none.
    package let screen: String?
    // What made it: `user` or `app`.
    package let origin: String
    package let startedFlow: StartedFlow?
    package let endedFlows: [FlowEnding]
}

// A flow that started, and the coordinator that runs it.
//
// Conformances:
// - `Equatable`, so two starts can be compared.
package nonisolated struct StartedFlow: Equatable {
    package let name: String
    package let owner: String
}

// A flow that ended, by itself or because the reader cancelled it.
//
// Conformances:
// - `Equatable`, so two endings can be compared.
package nonisolated struct FlowEnding: Equatable {
    package let flow: String
    package let isCancelled: Bool
}

// Reads the box the routers log for each change the reader sees. Its first line names the screen,
// and each line under it is a label and a value:
//
//     ┌─ 🧭 PUSH ▸ ProductDetailView ──────────────┐
//     │ previous     ProductListView · 2.0 s there │
//     │ by           app · ProductsCoordinator:114 │
//     │ route        Product (id: 4)               │
//     ├─ app ──────────────────────────────────────┤
package nonisolated enum JourneyBoxReader {
    private static let frame = CharacterSet(charactersIn: "┌┐│─ ")
    private static let separator = " · "
    private static let noScreenChange = " CHANGE "
    private static let newOwner = "NEW "
    private static let newFlow = "new flow "
    private static let flowSuffix = " flow"
    private static let app = "app"

    // What the box says, or `nil` when `text` isn't one.
    package static func read(_ text: String) -> JourneyChange? {
        let lines = text.split(separator: "\n").map(String.init)
        guard let first = lines.first, first.hasPrefix("┌"), let arrow = first.range(of: "▸ ") else {
            return nil
        }
        let title = first[arrow.upperBound...].trimmingCharacters(in: frame)
        let rows = rows(in: lines.dropFirst())
        let shown = name(in: rows["route"] ?? firstPart(of: title))
        return JourneyChange(
            screen: first.contains(noScreenChange) ? nil : shown,
            origin: rows["by"].map(firstPart) ?? app,
            startedFlow: startedFlow(title: title, rows: rows),
            endedFlows: endedFlows(in: rows)
        )
    }

    // The labels and values, up to the tree under them.
    private static func rows(in lines: ArraySlice<String>) -> [String: String] {
        let facts = lines.prefix { line in line.hasPrefix("│") }
        let pairs = facts.compactMap { line -> (String, String)? in
            let row = line.trimmingCharacters(in: frame)
            guard let space = row.firstIndex(of: " ") else {
                return nil
            }
            return (String(row[..<space]), row[space...].trimmingCharacters(in: .whitespaces))
        }
        return Dictionary(pairs) { first, _ in first }
    }

    // A box names the flow it started, or only the coordinator that runs it.
    private static func startedFlow(
        title: String,
        rows: [String: String]
    ) -> StartedFlow? {
        guard title.contains(separator + newOwner), let coordinator = rows["coordinator"] else {
            return nil
        }
        let owner = firstPart(of: coordinator)
        let flow = coordinator.range(of: newFlow).map { found in String(coordinator[found.upperBound...]) }
        return StartedFlow(name: flow ?? owner, owner: owner)
    }

    // `checkout flow · finished after 20.7 s`, one after the other with `; ` between.
    private static func endedFlows(in rows: [String: String]) -> [FlowEnding] {
        let endings = rows["ended"]?.components(separatedBy: "; ") ?? []
        return endings.map { ending in
            let name = firstPart(of: ending)
            return FlowEnding(
                flow: name.hasSuffix(flowSuffix) ? String(name.dropLast(flowSuffix.count)) : name,
                isCancelled: ending.contains("cancelled")
            )
        }
    }

    private static func firstPart(of text: String) -> String {
        text.components(separatedBy: separator).first ?? text
    }

    // `Product (id: 4)` without its values.
    private static func name(in text: String) -> String {
        text.components(separatedBy: " (").first ?? text
    }
}

// Sends each change's box to the journey.
//
// Conformances:
// - `LogHandler`, so `AppLogHandler` can pass it the routers' log.
package nonisolated struct JourneyHandler: LogHandler {
    package let journey: Journey

    package func isEnabled(level: LogLevel, category: LogCategory) -> Bool {
        category == .navigation && level >= .info
    }

    package func log(_ message: LogMessage) {
        guard let change = JourneyBoxReader.read(message.text) else {
            return
        }
        let date = Date()
        Task { @MainActor in
            journey.record(change, at: date)
        }
    }

    package func beginInterval(_ interval: LogInterval) { }

    package func endInterval(_ interval: LogInterval) { }
}
