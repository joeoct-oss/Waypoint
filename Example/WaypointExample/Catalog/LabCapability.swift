//
//  LabCapability.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// The nine things Waypoint does, as the Navigation Lab lists them. Each has a screen with the demos
// that show it.
//
// Conformances:
// - `String` raw values, so each capability has a stable name in accessibility identifiers.
// - `Codable` (from the raw values), so a capability can sit in an account route.
// - `CaseIterable`, so the Lab lists every capability from this one declaration.
package nonisolated enum LabCapability: String, CaseIterable, Codable {
    case stacks
    case tabs
    case sheets
    case links
    case guards
    case restoration
    case rootSwitch
    case alerts
    case mixed

    package var title: String {
        switch self {
        case .stacks:
            return "Stacks"
        case .tabs:
            return "Tabs and transactions"
        case .sheets:
            return "Sheets and flows"
        case .links:
            return "Links"
        case .guards:
            return "Guards"
        case .restoration:
            return "Restoration"
        case .rootSwitch:
            return "Root switch"
        case .alerts:
            return "Alerts and dialogs"
        case .mixed:
            return "Mixed UIKit and SwiftUI"
        }
    }

    package var summary: String {
        switch self {
        case .stacks:
            return "Push, pop, fallbacks, the back menu"
        case .tabs:
            return "Reselect, tabs that change, queued calls"
        case .sheets:
            return "Sizes, sheet over sheet, popovers"
        case .links:
            return "Product link, waiting link, bad link"
        case .guards:
            return "Sign in first, unsaved changes, feature off"
        case .restoration:
            return "Come back where you left, or part of it"
        case .rootSwitch:
            return "Login and back, with a sheet open"
        case .alerts:
            return "Confirm and inform as routes"
        case .mixed:
            return "Each kind hosting the other"
        }
    }

    package var symbolName: String {
        switch self {
        case .stacks:
            return "square.stack"
        case .tabs:
            return "rectangle.3.group"
        case .sheets:
            return "rectangle.bottomhalf.filled"
        case .links:
            return "link"
        case .guards:
            return "lock.shield"
        case .restoration:
            return "clock.arrow.circlepath"
        case .rootSwitch:
            return "arrow.left.arrow.right"
        case .alerts:
            return "exclamationmark.bubble"
        case .mixed:
            return "square.on.square"
        }
    }

    package var examples: [LabExample] {
        LabExample.allCases.filter { example in example.capability == self }
    }
}
