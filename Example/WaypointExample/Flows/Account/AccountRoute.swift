//
//  AccountRoute.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleNavigation
import ExampleStore
import WaypointCore

// A screen the account tab's router can push: orders, the wish list, addresses and their form,
// settings, and the Navigation Lab under settings.
//
// Conformances:
// - `TrackableScreen`, a `Route` the journey log names by its title.
package enum AccountRoute: TrackableScreen {
    case orders
    case order(Order)
    case wishlist
    case addresses
    case addAddress
    case settings
    case lab
    case labCapability(LabCapability)
    case labStory(ViewModelStory)
    case labTool(LabTool)

    package var title: String {
        switch self {
        case .orders:
            return "Orders"
        case .order(let order):
            return "Order \(order.id)"
        case .wishlist:
            return "Wish list"
        case .addresses:
            return "Addresses"
        case .addAddress:
            return "New address"
        case .settings:
            return "Settings"
        case .lab:
            return "Navigation Lab"
        case .labCapability(let capability):
            return capability.title
        case .labStory(let story):
            return story.title
        case .labTool(let tool):
            return tool.title
        }
    }

    // Whether a guest has to sign in before it shows.
    package var needsAccount: Bool {
        switch self {
        case .orders, .order, .wishlist, .addresses, .addAddress:
            return true
        case .settings, .lab, .labCapability, .labStory, .labTool:
            return false
        }
    }

    package var screenDisplayName: String? {
        title
    }
}

extension AccountRoute {
    // The path a launch into the Lab starts on: Settings and the Lab, then the capability of the
    // demo the launch asks for. Empty for any other launch.
    package static func launchPath(for launch: LaunchOptions) -> [AccountRoute] {
        guard launch.opensLab else {
            return []
        }
        let lab: [AccountRoute] = [
            .settings,
            .lab,
        ]
        guard let example = launch.labExample else {
            return lab
        }
        return lab + [.labCapability(example.capability)]
    }
}
