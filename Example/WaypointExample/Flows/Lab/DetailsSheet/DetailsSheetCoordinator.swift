//
//  DetailsSheetCoordinator.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import ExampleNavigation
import ExampleServices
import Observation
import WaypointCore

// The details sheet (SH-02): a product's details in a sheet that opens at medium and drags to
// large. The router gives the sheet its sizes, and each size the reader drags it to goes to the
// event log.
//
// Stand-in for Waypoint: sheet size changes. To port, delete `resize(to:)` once the router reports
// the size a sheet rests at.
//
// Conformances:
// - `Observable` (from `@Observable`), so the demo redraws when the sheet opens, closes or changes
//   size.
// - `StackCoordinating`, so Waypoint makes the demo's router and lets it go with the demo.
@Observable
package final class DetailsSheetCoordinator: StackCoordinating {
    private static let flowID = FlowID("labDetailsSheet")

    private let navigation: NavigationConfiguration
    private let events: EventLog
    private let onClose: () -> Void
    // Keeps what the sheet draws until it has slid away.
    private let sheet: PresentedSheet<LabDetailsRoute>
    // `var` because `showDetails()` starts it at medium and `resize(to:)` follows the reader.
    package private(set) var size: SheetDemoSize

    package var rootName: String {
        "Details sheet"
    }

    package var isShowingDetails: Bool {
        sheet.isShowing(over: router)
    }

    package var sheetRouter: StackRouter? {
        sheet.router
    }

    package var options: SheetOptions? {
        sheet.options
    }

    package init(
        navigation: NavigationConfiguration,
        events: EventLog,
        onClose: @escaping () -> Void
    ) {
        self.navigation = navigation
        self.events = events
        self.onClose = onClose
        sheet = PresentedSheet()
        size = .medium
    }

    package func makeRouter() -> StackRouter {
        StackRouter(
            flow: Self.flowID,
            configuration: navigation
        )
    }

    package func registerDestinations(on router: StackRouter) {
        router.register(LabDetailsRoute.self)
    }

    package func showDetails() {
        let route = LabDetailsRoute()
        size = .medium
        router.present(route, style: AppSheets.filters)
        sheet.keep(route, presentedBy: router)
    }

    // Takes the size the reader dragged the sheet to.
    package func resize(to detent: SheetDetent) {
        let newSize: SheetDemoSize = detent == .medium ? .medium : .large
        events.note("\(Self.flowID.name) resize \(size.title) → \(newSize.title), by user")
        size = newSize
    }

    // Takes the system's own dismissal, a swipe down.
    package func syncDetails(_ isShowing: Bool) {
        guard !isShowing else {
            return
        }
        router.dismiss()
    }

    package func dismissDetails() {
        router.dismiss()
    }

    package func releaseDetails() {
        sheet.release()
    }

    package func close() {
        onClose()
    }
}
