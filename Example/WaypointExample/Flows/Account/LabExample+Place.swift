//
//  LabExample+Place.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleNavigation

// The Lab's restoration demos save a sample place and start the window over, so the shop itself
// comes back to it.
extension LabExample {
    var place: PlaceSample? {
        switch self {
        case .comeBack:
            return .checkout
        case .partlyRestored:
            return .olderVersion
        default:
            return nil
        }
    }
}
