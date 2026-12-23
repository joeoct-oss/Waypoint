//
//  HeldLink.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import Foundation

// A link a guest opened that waits for them to sign in. The local store keeps it, so it still opens
// when the app was closed meanwhile, for a day.
//
// Conformances:
// - `Codable`, so the local store can save it.
package nonisolated struct HeldLink: Codable {
    private static let lifetime: TimeInterval = 24 * 60 * 60

    package let url: URL
    package let heldAt: Date

    package init(
        url: URL,
        heldAt: Date
    ) {
        self.url = url
        self.heldAt = heldAt
    }

    package func isFresh(at date: Date) -> Bool {
        date.timeIntervalSince(heldAt) < Self.lifetime
    }
}
