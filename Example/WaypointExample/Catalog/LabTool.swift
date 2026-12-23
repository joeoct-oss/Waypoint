//
//  LabTool.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// The developer tools under the Lab's capabilities: the whole navigation tree as text, the
// event log of every call and its outcome, the link tester, the catalog of link patterns,
// the saved place, the journey, the issues, the closed flows and the developer settings.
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
    case restoration
    case journey
    case issues
    case releasedFlows
    case developerSettings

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
        case .restoration:
            return "Restoration"
        case .journey:
            return "Journey"
        case .issues:
            return "Issues"
        case .releasedFlows:
            return "Released flows"
        case .developerSettings:
            return "Developer settings"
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
        case .restoration:
            return "Save the place, relaunch, bring it back"
        case .journey:
            return "What an analytics tool would get"
        case .issues:
            return "What went wrong, and where"
        case .releasedFlows:
            return "Closed flows should go away"
        case .developerSettings:
            return "Strict mode, log level and route trail"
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
        case .restoration:
            return "arrow.counterclockwise"
        case .journey:
            return "chart.bar"
        case .issues:
            return "exclamationmark.triangle"
        case .releasedFlows:
            return "memorychip"
        case .developerSettings:
            return "slider.horizontal.3"
        }
    }
}
