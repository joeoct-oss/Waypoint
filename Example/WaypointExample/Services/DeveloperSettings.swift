//
//  DeveloperSettings.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleStore
import Observation

// The Lab's developer settings, shared by every window and kept in the local store. In strict mode
// (TS-01) a call a fallback recovered, or one that was ignored, counts as a failure: a red toast
// names it with its file and line. Release builds never do, so they keep recovering.
//
// Stand-in for Waypoint: strict mode. To port, delete `isStrict`, `check(_:)` and `StrictFailure`,
// and set strict mode on the navigation configuration.
//
// Conformances:
// - `Observable` (from `@Observable`), so the settings and each screen's trail redraw on a change.
@Observable
package final class DeveloperSettings {
    private static let strictOutcomes: Set<EventOutcome> = [
        .recovered,
        .ignored,
    ]

    private let store: LocalStore
    // `var` because `update(_:)` changes it and `reload()` reads it again after Clear all data.
    package private(set) var preferences: DeveloperPreferences
    // `var` because each call strict mode caught replaces it.
    package private(set) var strictFailure: StrictFailure?
    // `var` because each call strict mode caught adds one.
    package private(set) var strictFailureCount: Int

    private var catchesCalls: Bool {
        #if DEBUG
            return preferences.isStrict
        #else
            return false
        #endif
    }

    package init(store: LocalStore) {
        self.store = store
        preferences = store.developerPreferences
        strictFailure = nil
        strictFailureCount = 0
    }

    package func update(_ change: (inout DeveloperPreferences) -> Void) {
        change(&preferences)
        store.developerPreferences = preferences
    }

    package func reload() {
        preferences = store.developerPreferences
        strictFailure = nil
        strictFailureCount = 0
    }

    // Counts `entry` as a failure when strict mode is on and the call didn't simply work.
    package func check(_ entry: EventLogEntry) {
        guard catchesCalls, Self.strictOutcomes.contains(entry.outcome) else {
            return
        }
        strictFailureCount += 1
        strictFailure = StrictFailure(
            number: strictFailureCount,
            text: entry.text.split(separator: "\n").first.map(String.init) ?? entry.text,
            callSite: entry.callSite
        )
    }
}

// A call strict mode counted as a failure: what the log said, and the file and line that made it.
//
// Conformances:
// - `Equatable`, so the tabs can tell a new failure from the one they showed.
package nonisolated struct StrictFailure: Equatable {
    // Tells two failures of the same call apart.
    package let number: Int
    package let text: String
    package let callSite: String
}
