//
//  RouterTrail.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI
import Waypoint

// Reads a screen's route trail from its stack router, so the trail is always the real path: the
// main tabs, the tab or the flow that presented the stack, then each route up to the screen, by
// its display name. A pushed product on Shop reads `main › shop › orbit lamp`.
//
// A stack presented from another stack starts with that stack's whole trail, so checkout reads
// `main › cart › checkout`. A stack with no router above it, such as a Lab demo, starts with its
// root name.
//
// The routes it names are `stepTypes`, which the screen chrome reads from the environment and the
// app's window sets (`TrailSteps.all`), so this file names no feature's routes and the features can
// live in their own modules. A route left out reads by its type name.
package struct RouterTrail {
    package static let tabsName = "main"
    private static let unnamedRoot = "flow"

    package let stepTypes: [any TrailStep.Type]

    // Whether the screen is the root of a tab, or of a flow with nothing above it but the tabs.
    // Such a screen shows a large title and no trail.
    package static func isRoot(
        on router: StackRouter,
        at route: AnyRoute?
    ) -> Bool {
        guard route == nil else {
            return false
        }
        return !(router.parent is StackRouter)
    }

    // `ProductReviewsRoute` reads `product reviews`.
    private static func readableName(of typeName: String) -> String {
        let base = typeName.hasSuffix("Route") ? String(typeName.dropLast(5)) : typeName
        let words = base.reduce(into: "") { text, character in
            if character.isUppercase, !text.isEmpty {
                text.append(" ")
            }
            text.append(character)
        }
        return words.lowercased()
    }

    // The trail of the screen that shows `route` on `router`, or of the stack's root screen when
    // `route` is `nil`.
    package func steps(
        on router: StackRouter,
        at route: AnyRoute?
    ) -> [String] {
        let path = router.state.path
        // The last copy, so the screen on top reads its whole path when a route is on it twice.
        let end = route.flatMap { path.lastIndex(of: $0) }.map { $0 + 1 } ?? 0
        return rootSteps(of: router) + path.prefix(end).map(name(of:))
    }

    private func rootSteps(of router: StackRouter) -> [String] {
        switch router.parent {
        case let tabs as TabRouter<MainTab>:
            return [Self.tabsName, tabName(of: router, in: tabs)]
        case let presenter as StackRouter:
            return steps(on: presenter, at: presenter.state.path.last) + [rootName(of: router)]
        default:
            return [rootName(of: router)]
        }
    }

    // The tab the stack belongs to, or the flow's own name when the tabs present it.
    private func tabName(
        of router: StackRouter,
        in tabs: TabRouter<MainTab>
    ) -> String {
        // The tabs share one stack, so it belongs to the selected tab. A flow the tabs present
        // keeps its own name.
        guard tabs.stacks == .perTab else {
            let isSharedStack = router === tabs.router(for: tabs.selection)
            return isSharedStack ? tabs.selection.title.lowercased() : rootName(of: router)
        }
        let tab = tabs.state.tabs.first { tabs.router(for: $0) === router }
        return tab?.title.lowercased() ?? rootName(of: router)
    }

    // The presented route's name, else the name the coordinator gave the root.
    private func rootName(of router: StackRouter) -> String {
        if let route = router.rootRoute {
            return name(of: route)
        }
        return router.rootName?.lowercased() ?? Self.unnamedRoot
    }

    private func name(of route: AnyRoute) -> String {
        for type in stepTypes {
            if let name = name(of: route, as: type) {
                return name
            }
        }
        return Self.readableName(of: route.routeKey.typeName)
    }

    private func name<Step: TrailStep>(
        of route: AnyRoute,
        as type: Step.Type
    ) -> String? {
        route.as(type)?.trailName
    }
}

// A route that names its step in the route trail.
//
// Conformances:
// - `Route`, so `RouterTrail` can find it in a router's path.
package protocol TrailStep: Route {
    var trailName: String { get }
}

extension TrailStep where Self: TrackableScreen {
    // The journey's name for the screen, in lower case: the display name, else the screen name.
    package var trailName: String {
        (screenDisplayName ?? Self.screenName).lowercased()
    }
}

extension EnvironmentValues {
    // Every route type the route trail names, which the app's window sets for every screen.
    @Entry var trailStepTypes: [any TrailStep.Type] = []
    // Whether every screen shows its route trail, which the developer settings turn off.
    @Entry var showsRouteTrail = true
}

extension View {
    // Has the route trail of every screen inside this view name `stepTypes`. The app's window
    // sets it once, with every route the app's trail names.
    package func trailStepTypes(_ stepTypes: [any TrailStep.Type]) -> some View {
        environment(\.trailStepTypes, stepTypes)
    }

    // Shows or hides the route trail of every screen inside this view.
    package func showsRouteTrail(_ shows: Bool) -> some View {
        environment(\.showsRouteTrail, shows)
    }
}
