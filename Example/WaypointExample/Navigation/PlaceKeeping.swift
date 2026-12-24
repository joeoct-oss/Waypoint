//
//  PlaceKeeping.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleStore

// Saves where the reader is and brings them back, as the Lab's restoration tool sees it.
// `PlaceKeeper` is the app's.
//
// Conformances:
// - `AnyObject`, so every feature shares the window's one keeper, and reading it follows it.
package protocol PlaceKeeping: AnyObject {
    // What the saved place holds, one line per part, with route values left out. Empty when nothing
    // is saved.
    var savedLines: [String] { get }

    // Saves the place the window shows now.
    func saveNow()

    // Saves a place the Lab made up, so the reader can see what coming back to it does.
    func saveSample(_ sample: PlaceSample)

    // Starts the window over from the splash, as a relaunch would, and restores the saved place.
    func relaunch()
}

extension PlaceKeeping {
    // Saves the made-up place and comes back to it.
    package func open(_ sample: PlaceSample) {
        saveSample(sample)
        relaunch()
    }
}

// A saved place the Lab makes up.
//
// Conformances:
// - `CaseIterable`, so the restoration tool lists every sample.
package nonisolated enum PlaceSample: CaseIterable {
    // Checkout over the cart, two screens deep in Shop.
    case checkout
    // Saved by an older version: one route is gone since, and the cart had another name.
    case olderVersion

    package var title: String {
        switch self {
        case .checkout:
            return "Save checkout over the cart"
        case .olderVersion:
            return "Save a place from an older version"
        }
    }
}
