//
//  PresentedDetailsView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI
import Waypoint

// The popover and UIKit sheet demos: one button, which opens the presentation from where it is.
//
// Stand-in for Waypoint: popovers and drawn presentations. To port, delete the two modifiers and
// give the route its style and destination.
struct PresentedDetailsView: View {
    // `var` because SwiftUI keeps the first coordinator it is given.
    @State var demo: PresentedDetailsCoordinator
    let onClose: () -> Void

    private var showsPopover: Bool {
        demo.isShowing && demo.content == .popover
    }

    private var showsSizeGuide: Bool {
        demo.isShowing && demo.content == .sizeGuide
    }

    var body: some View {
        WaypointStack(demo.router) {
            List {
                Section {
                    openButton
                } footer: {
                    Text(demo.content.summary)
                }
            }
            .exampleList()
            .navigationTitle(demo.content.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { DemoCloseItem(onClose: onClose) }
        }
        .sheet(
            isPresented: Binding(reading: showsSizeGuide, writing: demo.sync),
            onDismiss: demo.release
        ) {
            SizeGuideView(onDone: demo.dismiss)
                .ignoresSafeArea()
                .sheetOptions(demo.options)
        }
    }

    // A narrow window turns SwiftUI's popover into a sheet by itself.
    private var openButton: some View {
        Button("Open", action: demo.present)
            .accessibilityIdentifier(Identifiers.popoverOpen)
            .popover(isPresented: Binding(reading: showsPopover, writing: demo.sync)) {
                details
                    .onDisappear(perform: demo.release)
            }
    }

    @ViewBuilder
    private var details: some View {
        if let router = demo.sheetRouter {
            WaypointStack(router) {
                LabDetailsView {
                    Button("Done", action: demo.dismiss)
                        .accessibilityIdentifier(Identifiers.popoverContent)
                }
            }
            .frame(minWidth: 320, minHeight: 400)
            .sheetOptions(demo.options)
        }
    }
}
