//
//  AppCoordinator.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleNavigation
import SwiftUI

// The app's navigation starts here. The app asks for each window's view with
// `makeWindow(services:launch:)`, and each call makes a new coordinator, so two iPad windows never
// share a root or a stack. The coordinator owns the root: the splash, then the main tabs, which
// guests and signed-in readers share; an action that needs an account asks for it in a sheet over
// the tabs. Clear all data in Settings clears the store and starts the window over from the splash.
// Screens report, coordinators decide: `make…Flow()` builds a flow, `show…()` navigates.
//
// Until the SwiftUI renderer is built, coordinators keep plain SwiftUI state (a root, a path, a
// selected tab, a presented sheet). Each piece is the seam for one Waypoint router: the root
// becomes a root router, paths become stack routers, the tab selection a tab router, and
// `makeWindow(services:launch:)` returns `WaypointRoot { AppCoordinator(...) }`. The screens and
// their callbacks stay as they are.
//
// Conformances:
// - `Observable` (from `@Observable`), so the window redraws when the root switches.
@Observable
final class AppCoordinator {
    private let factory: AppFactory
    // `var` because Clear all data starts the window over without the launch's own destination.
    private var launch: LaunchOptions
    // `var` because a link can come while the splash is up, and `showMainFlow()` hands it over.
    private var pendingLink: URL?
    // `var` because `showMainFlow()` and `startOver()` switch it.
    private(set) var root: AppRoot

    // Whether the developer settings keep the route trail on every screen.
    var showsRouteTrail: Bool {
        factory.services.developer.preferences.showsTrail
    }

    // Whether the launch itself says where to start, so the saved place stays out of the way.
    private var opensElsewhere: Bool {
        pendingLink != nil || launch.opensLab || !launch.shopSteps.productIDs.isEmpty
    }

    // `factory` builds the splash, the main tabs and their coordinator.
    init(
        factory: AppFactory,
        launch: LaunchOptions
    ) {
        self.factory = factory
        self.launch = launch
        pendingLink = launch.link
        root = .splash
    }

    static func makeWindow(
        services: AppServices,
        launch: LaunchOptions
    ) -> some View {
        AppWindow {
            AppCoordinator(
                factory: AppFactory(services: services),
                launch: launch
            )
        }
    }

    @ViewBuilder
    func makeFlow(for root: AppRoot) -> some View {
        switch root {
        case .splash:
            makeSplashFlow()
        case .main(let main):
            makeMainFlow(main)
        }
    }

    func showMainFlow() {
        let main = factory.makeMain(
            launch: launch,
            onClearAllData: { [weak self] in self?.startOver() }
        )
        // A launch into a restoration demo saved its place, so the window starts over from it.
        guard !main.places.awaitsRelaunch else {
            launch = launch.startingOver()
            showMainFlow()
            return
        }
        root = .main(main)
        main.places.setRelaunch { [weak self] in
            self?.relaunch()
        }
        if !opensElsewhere {
            main.places.restore()
        }
        main.links.start(with: pendingLink)
        pendingLink = nil
    }

    // Takes a link from outside the app. One that comes during the splash opens once the tabs show.
    func open(_ url: URL) {
        guard case .main(let main) = root else {
            pendingLink = url
            return
        }
        main.links.receive(url)
    }

    // Saves where the reader is, as the app goes to the background.
    func savePlace() {
        guard case .main(let main) = root else {
            return
        }
        main.places.saveInBackground()
    }

    // Clear all data: nothing the app kept is left, the saved place included.
    func startOver() {
        factory.services.clearAll()
        relaunch()
    }

    // Starts the window over from the splash, as a launch from the Home Screen would.
    private func relaunch() {
        launch = launch.startingOver()
        root = .splash
    }

    private func makeSplashFlow() -> some View {
        factory.makeSplash(
            duration: launch.splashDuration,
            onFinished: { self.showMainFlow() }
        )
    }

    private func makeMainFlow(_ main: MainCoordinator) -> some View {
        factory.makeMainTabs(main)
    }
}
