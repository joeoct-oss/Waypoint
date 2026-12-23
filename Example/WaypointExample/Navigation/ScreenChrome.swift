//
//  ScreenChrome.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI
import Waypoint

// What every screen shows around its content: the title, the kind when the screen belongs to one
// kind, and the route trail, which `RouterTrail` reads from the screen's stack router. The root of
// a tab, or of a flow with only the tabs above it, shows a large title and no trail, since the
// trail would only repeat the title. Any other screen shows its title inline, with the trail.
//
// From iOS 26 the system bars are Liquid Glass, so the chrome stays inside them: the trail is the
// navigation bar's subtitle, the kind is a plain toolbar item that the bar draws in glass, and
// content scrolls under the bars. Earlier systems show the trail as a strip on the bar material
// below the bar.
//
// The chrome never touches the tab bar: each stack hides it on the screens pushed above a tab's
// root, so a screen in a sheet or a full-screen cover sends nothing.
//
// Conformances:
// - `ViewModifier`, so the app coordinator gives every screen the same chrome with
//   `.screenChrome(...)`.
package struct ScreenChrome: ViewModifier {
    // The strip's material stays inside the safe area, so it never covers the navigation bar.
    private static let trailBackdropEdges: Edge.Set = []

    package let title: String
    package let kind: FlowKind?
    package let router: StackRouter
    package let route: AnyRoute?
    @Environment(\.trailStepTypes) private var trailStepTypes
    @Environment(\.showsRouteTrail) private var showsRouteTrail

    private var trail: [String] {
        RouterTrail(stepTypes: trailStepTypes).steps(on: router, at: route)
    }

    private var isRoot: Bool {
        RouterTrail.isRoot(on: router, at: route)
    }

    private var announcement: ScreenAnnouncement {
        ScreenAnnouncement(title: title, isRoot: isRoot)
    }

    private var titleDisplayMode: NavigationBarItem.TitleDisplayMode {
        isRoot ? .large : .inline
    }

    private var showsTrail: Bool {
        showsRouteTrail && !isRoot
    }

    private var trailText: String {
        showsTrail ? trail.joined(separator: " › ") : ""
    }

    @ViewBuilder
    private var trailStrip: some View {
        if showsTrail {
            makeTrailStrip()
        }
    }

    @ToolbarContentBuilder
    private var kindItem: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            if let kind {
                KindChip(kind: kind)
            }
        }
    }

    @ViewBuilder
    package func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            makeGlassChrome(content)
                .modifier(announcement)
        } else {
            makeClassicChrome(content)
                .modifier(announcement)
        }
    }

    @available(iOS 26.0, *)
    private func makeGlassChrome(_ content: Content) -> some View {
        content
            .background(Palette.background.color)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(titleDisplayMode)
            .navigationSubtitle(trailText)
            .toolbar { kindItem }
    }

    private func makeTrailStrip() -> some View {
        RouteTrail(steps: trail)
            .padding(.horizontal, Spacing.large)
            .padding(.vertical, Spacing.small)
            .background(.bar, ignoresSafeAreaEdges: Self.trailBackdropEdges)
    }

    private func makeClassicChrome(_ content: Content) -> some View {
        content
            .safeAreaInset(edge: .top, spacing: 0) { trailStrip }
            .background(Palette.background.color)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(titleDisplayMode)
            .toolbar { kindItem }
    }
}

extension View {
    // The chrome of the screen that shows `route` on `router`, or of the stack's root screen when
    // `route` is `nil`.
    package func screenChrome(
        title: String,
        kind: FlowKind?,
        router: StackRouter,
        route: AnyRoute?
    ) -> some View {
        let chrome = ScreenChrome(
            title: title,
            kind: kind,
            router: router,
            route: route
        )
        return modifier(chrome)
    }
}
