//
//  FlowKind.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// The UI framework a flow is built with.
//
// Conformances:
// - `String` raw values, so each kind has a stable name.
// - `Codable` (from the raw values), so a kind can be saved with a route.
// - `CaseIterable`, so the Lab's switch offers both kinds in one order.
package nonisolated enum FlowKind: String, CaseIterable, Codable {
    case swiftUI = "swiftui"
    case uiKit = "uikit"

    package var title: String {
        switch self {
        case .swiftUI:
            return "SwiftUI"
        case .uiKit:
            return "UIKit"
        }
    }
}
