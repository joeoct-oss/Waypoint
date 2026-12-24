//
//  LabTool.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// The developer tools under the Lab's capabilities: the whole navigation tree as text, the
// event log of every call and its outcome, the link tester and the catalog of link patterns.
//
// Conformances:
// - `String` raw values, so each tool has a stable name in accessibility identifiers.
// - `Codable` (from the raw values), so a tool can sit in an account route.
// - `CaseIterable`, so the Lab lists every tool from this one declaration.
// - `Hashable` (from the raw values), so the account stack can push a tool's screen.
package nonisolated enum LabTool: String, CaseIterable, Codable {
    case navigationTree
    case eventLog
    case linkTester
    case linkCatalog

    package var title: String {
        switch self {
        case .navigationTree:
            return "Navigation tree"
        case .eventLog:
            return "Event log"
        case .linkTester:
            return "Link tester"
        case .linkCatalog:
            return "Link catalog"
        }
    }

    package var summary: String {
        switch self {
        case .navigationTree:
            return "Every router and route in the app, as text"
        case .eventLog:
            return "Every call and what it did"
        case .linkTester:
            return "Send a link through the inbox"
        case .linkCatalog:
            return "Every pattern the app opens"
        }
    }

    package var symbolName: String {
        switch self {
        case .navigationTree:
            return "point.3.connected.trianglepath.dotted"
        case .eventLog:
            return "list.bullet.rectangle"
        case .linkTester:
            return "link"
        case .linkCatalog:
            return "book.closed"
        }
    }
}
