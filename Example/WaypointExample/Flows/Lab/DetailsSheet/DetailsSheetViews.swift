//
//  DetailsSheetViews.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI
import Waypoint

// Draws the details sheet demo: its own screen, and the sheet its router presents.
//
// Stand-in for Waypoint: drawn presentations. To port, delete the `.sheet` once Waypoint draws what
// the router presents.
package struct DetailsSheetFlowView: View {
    package let demo: DetailsSheetCoordinator

    package var body: some View {
        WaypointStack(demo.router) {
            DetailsSheetRootView(demo: demo)
        }
        .sheet(
            isPresented: Binding(reading: demo.isShowingDetails, writing: demo.syncDetails),
            onDismiss: demo.releaseDetails
        ) {
            details
        }
    }

    @ViewBuilder
    private var details: some View {
        if let router = demo.sheetRouter {
            WaypointStack(router) {
                LabDetailsView {
                    LabeledContent("Size", value: demo.size.title)
                        .accessibilityIdentifier(Identifiers.detailsSize)
                    Button("Done", action: demo.dismissDetails)
                }
            }
            .sheetOptions(demo.options, onResize: demo.resize)
        }
    }
}

// The details sheet demo's own screen, with the button that opens the sheet.
package struct DetailsSheetRootView: View {
    package let demo: DetailsSheetCoordinator

    private var closeItem: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Close", systemImage: "xmark", action: demo.close)
                .accessibilityIdentifier(Identifiers.labDemoClose)
        }
    }

    package var body: some View {
        List {
            Section {
                Button("Show details", action: demo.showDetails)
                    .accessibilityIdentifier(Identifiers.detailsOpen)
            } footer: {
                Text("The sheet opens at medium. Drag it to large: the event log keeps each size.")
            }
        }
        .exampleList()
        .navigationTitle("Details sheet")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { closeItem }
    }
}

// A product's details, which the details sheet and the root switch show in a sheet. The demo adds
// its own controls under them.
//
// Conformances:
// - `Controls: View`: what the demo adds.
package struct LabDetailsView<Controls: View>: View {
    package let controls: Controls

    package var body: some View {
        List {
            Section {
                LabeledContent("Ships to", value: "Home")
                LabeledContent("Delivery", value: "Tomorrow")
                LabeledContent("Returns", value: "30 days")
                LabeledContent("Warranty", value: "2 years")
            }
            Section {
                controls
            }
            Section {
                LabeledContent("Materials", value: "Aluminium, linen")
                LabeledContent("Size", value: "32 cm")
                LabeledContent("Weight", value: "1.2 kg")
                LabeledContent("Power", value: "USB-C, 10 W")
            }
        }
        .exampleList()
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(Identifiers.details)
    }

    package init(@ViewBuilder controls: () -> Controls) {
        self.controls = controls()
    }
}
