//
//  RootSwitchTabsCoordinator.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI
import Waypoint

// The tabs of the root switch demo, made new for each sign in: four tabs, each with a stack of its
// own, which start on Shop.
//
// Conformances:
// - `TabCoordinator`, so Waypoint makes its router and hands each tab's coordinator its stack.
package final class RootSwitchTabsCoordinator: TabCoordinator {
    private static let flowID = FlowID("labRoot")

    private let factory: LabFactory
    private let navigation: NavigationConfiguration
    // The demo keeps this coordinator, so it is held without keeping it alive.
    // `var` because a weak reference must be one: it reads `nil` once the Lab lets the demo go.
    private weak var demo: RootSwitchCoordinator?
    // `var` because each tab's coordinator is made the first time Waypoint asks for it, and kept.
    private var children: [DemoTab: RootSwitchTabCoordinator]

    // Shop's stack, which presents the demo's sheets.
    package var shop: StackRouter {
        router.router(for: .shop)
    }

    // `LabFactory` makes it, and builds each tab's coordinator.
    package init(
        factory: LabFactory,
        navigation: NavigationConfiguration,
        demo: RootSwitchCoordinator
    ) {
        self.factory = factory
        self.navigation = navigation
        self.demo = demo
        children = [:]
    }

    package func makeRouter() -> TabRouter<DemoTab> {
        TabRouter(
            tabs: DemoTab.allCases,
            selection: .shop,
            flow: Self.flowID,
            configuration: navigation
        )
    }

    package func tabCoordinator(for tab: DemoTab) -> any StackCoordinator {
        child(for: tab)
    }

    package func child(for tab: DemoTab) -> RootSwitchTabCoordinator {
        if let kept = children[tab] {
            return kept
        }
        let child = factory.makeRootSwitchTab(tab, demo: demo)
        children[tab] = child
        return child
    }
}

// One tab of the root switch demo, on a stack of its own.
//
// Conformances:
// - `StackCoordinator`, so Waypoint makes its router, makes it the tab's stack, and draws it.
package final class RootSwitchTabCoordinator: StackCoordinator {
    private let tab: DemoTab
    private let factory: LabFactory
    // `var` because a weak reference must be one: it reads `nil` once the Lab lets the demo go.
    private weak var demo: RootSwitchCoordinator?

    package var root: some View {
        if let demo {
            factory.makeRootSwitchScreen(
                tab: tab,
                demo: demo
            )
        }
    }

    // `LabFactory` makes it, and builds its screen.
    package init(
        tab: DemoTab,
        demo: RootSwitchCoordinator?,
        factory: LabFactory
    ) {
        self.tab = tab
        self.demo = demo
        self.factory = factory
    }

    // Registers what Shop's stack presents rather than pushes.
    package func registerDestinations(on router: StackRouter) {
        router.register(WhatsNewRoute.self)
        router.register(LabDetailsRoute.self)
    }
}
