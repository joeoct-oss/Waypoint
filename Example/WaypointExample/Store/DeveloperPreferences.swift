//
//  DeveloperPreferences.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// What the Lab's developer settings and its restoration tool remember between launches.
//
// Conformances:
// - `Codable`, so the local store can save it.
// - `Equatable`, so a change can be told from no change.
package nonisolated struct DeveloperPreferences: Codable, Equatable {
    package static let standard = DeveloperPreferences()

    // `var` because the settings' switch flips it: a recovered or ignored call counts as a failure.
    package var isStrict: Bool
    // `var` because the settings' switch flips it: the console shows route values.
    package var revealsValues: Bool
    // `var` because the settings' picker sets it: the lowest level the console shows.
    package var logLevel: ConsoleLevel
    // `var` because the settings' switch flips it: each screen shows its route trail.
    package var showsTrail: Bool
    // `var` because the restoration tool's switch flips it: the place is saved in the background.
    package var savesPlace: Bool
    // `var` because the restoration tool's switch flips it: sheets and covers come back too.
    package var bringsBackSheets: Bool

    private init() {
        isStrict = false
        revealsValues = true
        logLevel = .info
        showsTrail = true
        savesPlace = true
        bringsBackSheets = true
    }
}

// The lowest level a debug build's console shows.
//
// Conformances:
// - `String` raw values, so the picker shows them and the preferences save them.
// - `Codable`, so the preferences can save one.
// - `CaseIterable`, so the picker lists every level.
package nonisolated enum ConsoleLevel: String, Codable, CaseIterable {
    case debug
    case info
    case notice
    case error
}
