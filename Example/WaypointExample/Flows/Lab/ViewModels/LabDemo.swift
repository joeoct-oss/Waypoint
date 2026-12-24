//
//  LabDemo.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// A demo the Lab presents: the product in one navigation style, the product whose reviews arrive
// late, a view whose navigation wrapper has no router above it, the Detail push flow from one of
// its screens, the Tabs or Sheet story, the details sheet, the root
// switch, or one that keeps its own coordinator.
//
// Conformances:
// - `Hashable`, so `.fullScreenCover(item:)` can tell one demo from another.
// - `Identifiable`, so `.fullScreenCover(item:)` shows one demo at a time.
package enum LabDemo: Hashable, Identifiable {
    case style(NavigationStyle)
    case lateResult
    case noRouter
    case detailPush
    case detailPushOnProduct
    case detailPushOnCart
    case tabs
    case sheet
    case detailsSheet
    case rootSwitch(RootSwitchStart)
    case own(LabOwnDemo)

    package var id: Self {
        self
    }

    // Whether the demo runs on the shop router the Lab makes for the Views and view models demos.
    package var usesSharedRouter: Bool {
        switch self {
        case .style, .lateResult, .noRouter:
            return true
        default:
            return false
        }
    }

    // Where Detail push opens, or `nil` for another demo.
    package var detailPushStart: DetailPushStart? {
        switch self {
        case .detailPush:
            return .list
        case .detailPushOnProduct:
            return .product
        case .detailPushOnCart:
            return .cart
        default:
            return nil
        }
    }
}
