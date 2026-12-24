//
//  PresentedDetailsCoordinator.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleNavigation
import Observation
import WaypointCore

// Two demos with one screen and one presentation: a popover that becomes a sheet on a narrow window
// (SH-09), and a UIKit screen in a sheet over SwiftUI (MX-02). The router presents both the same
// way, so Done, a tap outside and a swipe down close them alike and the event log has each one.
//
// Conformances:
// - `StackCoordinating`, so Waypoint makes its router.
// - `Observable` (from `@Observable`), so the demo redraws when the presentation changes.
@Observable
package final class PresentedDetailsCoordinator: StackCoordinating {
    private static let flowID = FlowID("labPresented")

    let content: PresentedDetailsContent
    private let navigation: NavigationConfiguration
    // Keeps what the sheet draws until it has slid away.
    private let sheet: PresentedSheet<PresentedDetailsContent>

    package var rootName: String {
        content.title
    }

    package var isShowing: Bool {
        sheet.isShowing(over: router)
    }

    var sheetRouter: StackRouter? {
        sheet.router
    }

    var options: SheetOptions? {
        sheet.options
    }

    package init(
        content: PresentedDetailsContent,
        navigation: NavigationConfiguration
    ) {
        self.content = content
        self.navigation = navigation
        sheet = PresentedSheet()
    }

    package func makeRouter() -> StackRouter {
        StackRouter(flow: Self.flowID, configuration: navigation)
    }

    package func registerDestinations(on router: StackRouter) {
        router.register(LabDetailsRoute.self)
    }

    package func present() {
        router.present(LabDetailsRoute(), style: AppSheets.sizeGuide)
        sheet.keep(content, presentedBy: router)
    }

    package func dismiss() {
        router.dismiss()
    }

    // Takes the system's own dismissal, a swipe down or a tap outside.
    package func sync(_ isShowing: Bool) {
        guard !isShowing else {
            return
        }
        dismiss()
    }

    func release() {
        guard !isShowing else {
            return
        }
        sheet.release()
    }
}

// Which of the two demos it is.
package enum PresentedDetailsContent {
    case popover
    case sizeGuide

    var title: String {
        switch self {
        case .popover:
            return "Popover"
        case .sizeGuide:
            return "UIKit sheet"
        }
    }

    var summary: String {
        switch self {
        case .popover:
            return "On a wide window it points at the button. On a narrow one the same content is a sheet."
        case .sizeGuide:
            return "A UIKit table in a sheet the SwiftUI stack's router presents."
        }
    }
}
