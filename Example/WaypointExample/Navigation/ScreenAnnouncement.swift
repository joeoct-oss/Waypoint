//
//  ScreenAnnouncement.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI
import UIKit

// Tells VoiceOver that a new screen shows, and its title, the first time the screen appears
// (AX-01). A link that opens a path announces only its last screen, since the ones under it never
// appear. Coming back announces nothing: the focus returns to the row (`RowButton`).
//
// Stand-in for Waypoint: focus after a change. To port, delete this once Waypoint moves the focus
// to the screen it shows.
//
// Conformances:
// - `ViewModifier`, so the screen chrome gives it to every screen.
struct ScreenAnnouncement: ViewModifier {
    let title: String
    // Whether the screen is a tab's root, which the tab bar already announces.
    let isRoot: Bool

    // `var` because the first appearance sets it.
    @State private var hasAnnounced = false

    func body(content: Content) -> some View {
        content.onAppear(perform: announce)
    }

    private func announce() {
        guard !isRoot, !hasAnnounced else {
            return
        }
        hasAnnounced = true
        UIAccessibility.post(notification: .screenChanged, argument: title)
    }
}
