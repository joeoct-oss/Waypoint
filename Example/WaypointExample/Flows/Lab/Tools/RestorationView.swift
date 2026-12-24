//
//  RestorationView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleNavigation
import ExampleServices
import SwiftUI

// The Lab's restoration tool (RS-01, RS-02, RS-03): what the saved place holds, whether the app
// saves it in the background and brings sheets back, and a relaunch that restores it. The samples
// save a place the reader didn't have to visit first.
package struct RestorationView: View {
    package let places: any PlaceKeeping
    package let developer: DeveloperSettings

    package var body: some View {
        List {
            snapshotSection
            optionsSection
            actionsSection
            samplesSection
        }
        .exampleList()
    }

    private var snapshotSection: some View {
        Section("Snapshot") {
            if places.savedLines.isEmpty {
                Text("Nothing is saved yet")
                    .foregroundStyle(Palette.textSecondary.color)
            } else {
                OutputText(places.savedLines.joined(separator: "\n"))
                    .accessibilityIdentifier(Identifiers.restoreSnapshot)
            }
        }
    }

    private var optionsSection: some View {
        Section {
            Toggle(
                "Bring back sheets and covers",
                isOn: Binding(reading: developer.preferences.bringsBackSheets, writing: setBringsBackSheets)
            )
            .accessibilityIdentifier(Identifiers.restoreSheets)
            Toggle(
                "Save when the app goes to background",
                isOn: Binding(reading: developer.preferences.savesPlace, writing: setSavesPlace)
            )
            .accessibilityIdentifier(Identifiers.restoreInBackground)
        }
    }

    private var actionsSection: some View {
        Section {
            PrimaryActionButton(
                title: "Relaunch and restore",
                identifier: Identifiers.restoreRelaunch,
                action: places.relaunch
            )
            .disabled(places.savedLines.isEmpty)
            Button("Save snapshot now", action: places.saveNow)
                .accessibilityIdentifier(Identifiers.restoreSave)
        }
    }

    private var samplesSection: some View {
        Section("Samples") {
            ForEach(PlaceSample.allCases, id: \.self) { sample in
                Button(sample.title) {
                    places.saveSample(sample)
                }
            }
        }
    }

    package init(
        places: any PlaceKeeping,
        developer: DeveloperSettings
    ) {
        self.places = places
        self.developer = developer
    }

    private func setBringsBackSheets(_ bringsBack: Bool) {
        developer.update { preferences in
            preferences.bringsBackSheets = bringsBack
        }
    }

    private func setSavesPlace(_ saves: Bool) {
        developer.update { preferences in
            preferences.savesPlace = saves
        }
    }
}
