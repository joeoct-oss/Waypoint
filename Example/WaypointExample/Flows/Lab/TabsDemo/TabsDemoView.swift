//
//  TabsDemoView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI

// Draws the Tabs story's tab container with the system tab bar, one tab for each tab the router
// has now.
//
// Stand-in for Waypoint: drawn tabs. To port, delete this once Waypoint draws the tab bar from
// the tab router.
package struct TabsDemoFlowView: View {
    package let demo: TabsDemoCoordinator

    package var body: some View {
        TabView(selection: Binding(reading: demo.router.selection, writing: demo.selectTab)) {
            ForEach(demo.router.state.tabs, id: \.self) { tab in
                demo.makeTabFlow(for: tab)
                    .tabItem { Label(tab.title, systemImage: tab.symbolName) }
                    .tag(tab)
            }
        }
        .accessibilityIdentifier(Identifiers.tabsDemo)
    }
}

// One tab of the Tabs story: which tab is selected, the button that changes the tabs, and Close.
// The view only reports the taps.
package struct TabsDemoView: View {
    package let tab: DemoTab
    package let selection: DemoTab
    package let showsAllTabs: Bool
    package let onChangeTabs: () -> Void
    package let onClose: () -> Void

    private var buttonTitle: String {
        showsAllTabs ? "Show two tabs" : "Show all four tabs"
    }

    private var closeItem: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Close", systemImage: "xmark", action: onClose)
                .accessibilityIdentifier(Identifiers.labDemoClose)
        }
    }

    package var body: some View {
        List {
            Section {
                LabeledContent("Selected", value: selection.title)
                    .accessibilityIdentifier(Identifiers.tabsDemoSelection)
            } footer: {
                Text("Removing the selected tab falls back to Shop. Keeping it keeps the selection.")
            }
            Section {
                Button(buttonTitle, action: onChangeTabs)
                    .accessibilityIdentifier(Identifiers.tabsDemoChange)
            }
        }
        .exampleList()
        .navigationTitle(tab.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { closeItem }
    }
}
