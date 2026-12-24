//
//  TabsDemoView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleStore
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

// The product a tab of the Tabs story pushed, under the tab bar.
package struct TabsDemoProductView: View {
    package let product: Product
    package let tab: DemoTab

    package var body: some View {
        List {
            ProductRowContent(product: product, detail: "Pushed on \(tab.title)'s own stack")
            LabNote(
                title: "Tap \(tab.title) again",
                detail: "TabRouter(popsToRootOnReselect: true) pops this tab to its root. The other tabs "
                    + "keep their stacks, and the shop turns this off."
            )
        }
        .exampleList()
        .navigationTitle(product.name)
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(Identifiers.tabsDemoPushed)
    }
}

// What the buttons on a tab of the Tabs story report.
package struct TabsDemoActions {
    package let onChangeTabs: () -> Void
    package let onPush: () -> Void
    package let onClose: () -> Void
}

// One tab of the Tabs story: which tab is selected, the button that changes the tabs, and Close.
// The view only reports the taps.
package struct TabsDemoView: View {
    package let tab: DemoTab
    package let selection: DemoTab
    package let showsAllTabs: Bool
    package let actions: TabsDemoActions

    private var buttonTitle: String {
        showsAllTabs ? "Show two tabs" : "Show all four tabs"
    }

    private var closeItem: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Close", systemImage: "xmark", action: actions.onClose)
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
                Button(buttonTitle, action: actions.onChangeTabs)
                    .accessibilityIdentifier(Identifiers.tabsDemoChange)
            }
            Section {
                Button("Open a product in this tab", action: actions.onPush)
                    .accessibilityIdentifier(Identifiers.tabsDemoPush)
            } footer: {
                Text("The tab bar stays. Tap this tab again to come back here in one change.")
            }
        }
        .exampleList()
        .navigationTitle(tab.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { closeItem }
    }
}
