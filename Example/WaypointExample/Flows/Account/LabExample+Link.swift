//
//  LabExample+Link.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import Foundation

// The Lab's link and guard demos run in the shop itself: each sends its link through the window's
// inbox, as if it came from outside the app.
extension LabExample {
    var link: URL? {
        linkSample.flatMap { sample in URL(string: sample.link) }
    }

    private var linkSample: LinkSample? {
        switch self {
        case .productLink:
            return .product
        case .waitingLink:
            return .order
        case .badLink:
            return .missingProduct
        case .featureOff:
            return .reviews
        default:
            return nil
        }
    }
}
