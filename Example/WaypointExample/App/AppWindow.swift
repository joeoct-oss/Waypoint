//
//  AppWindow.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import ExampleNavigation
import SwiftUI

// Holds one window's app coordinator, made once, and draws its current root. Apps never write this
// view: they call `AppCoordinator.makeWindow(services:launch:)`. Once the SwiftUI renderer is
// built, `makeWindow` returns `WaypointRoot { AppCoordinator(...) }` instead and this file goes
// away, with the same shape: one coordinator per window.
//
// Stand-in for Waypoint: app root. To port, delete this once `WaypointRoot` switches the
// window's root.
struct AppWindow: View {
    // `var` because SwiftUI sets it once, from `init`.
    @State private var app: AppCoordinator
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        app.makeFlow(for: app.root)
            .tint(Palette.brand.color)
            .trailStepTypes(TrailSteps.all)
            .showsRouteTrail(app.showsRouteTrail)
            .onOpenURL { url in
                app.open(url)
            }
            .onChange(of: scenePhase) { _, phase in
                savePlace(in: phase)
            }
    }

    init(makeCoordinator: () -> AppCoordinator) {
        _app = State(initialValue: makeCoordinator())
    }

    private func savePlace(in phase: ScenePhase) {
        guard phase == .background else {
            return
        }
        app.savePlace()
    }
}
