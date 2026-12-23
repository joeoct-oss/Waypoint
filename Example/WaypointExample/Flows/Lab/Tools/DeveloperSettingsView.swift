//
//  DeveloperSettingsView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleServices
import ExampleStore
import SwiftUI

// The Lab's developer settings (TS-01), kept between launches: strict mode, the route trail, and
// what the console shows, which the routers read when the app starts.
package struct DeveloperSettingsView: View {
    package let developer: DeveloperSettings

    private var preferences: DeveloperPreferences {
        developer.preferences
    }

    package var body: some View {
        List {
            strictSection
            Section {
                Toggle("Route trail", isOn: Binding(reading: preferences.showsTrail, writing: setShowsTrail))
                    .accessibilityIdentifier(Identifiers.showTrail)
            } footer: {
                Text("The strip at the top of each screen.")
            }
            consoleSection
        }
        .exampleList()
    }

    private var strictSection: some View {
        Section {
            Toggle("Strict mode", isOn: Binding(reading: preferences.isStrict, writing: setStrict))
                .accessibilityIdentifier(Identifiers.strictMode)
            LabeledContent("Counted since launch", value: developer.strictFailureCount, format: .number)
        } footer: {
            Text(
                "Recovered and ignored calls count as failures, and a red toast names the file and line. "
                    + "Release builds keep recovering."
            )
        }
    }

    private var consoleSection: some View {
        Section {
            Toggle("Private values", isOn: Binding(reading: preferences.revealsValues, writing: setRevealsValues))
                .accessibilityIdentifier(Identifiers.revealValues)
            Picker("Log level", selection: Binding(reading: preferences.logLevel, writing: setLogLevel)) {
                ForEach(ConsoleLevel.allCases, id: \.self) { level in
                    Text(level.rawValue)
                }
            }
            .accessibilityIdentifier(Identifiers.logLevel)
        } header: {
            Text("Console")
        } footer: {
            Text("Debug builds only, from the next launch.")
        }
    }

    package init(developer: DeveloperSettings) {
        self.developer = developer
    }

    private func setStrict(_ isStrict: Bool) {
        developer.update { preferences in
            preferences.isStrict = isStrict
        }
    }

    private func setShowsTrail(_ shows: Bool) {
        developer.update { preferences in
            preferences.showsTrail = shows
        }
    }

    private func setRevealsValues(_ reveals: Bool) {
        developer.update { preferences in
            preferences.revealsValues = reveals
        }
    }

    private func setLogLevel(_ level: ConsoleLevel) {
        developer.update { preferences in
            preferences.logLevel = level
        }
    }
}
