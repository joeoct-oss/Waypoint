//
//  LabDemoCover.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import SwiftUI
import Waypoint

// The Lab's view and view-model demos, full screen. `MainTabView` gives it to the stack around the
// tabs, since the Lab is pushed and a cover on the tab's root doesn't show under a pushed screen.
//
// Stand-in for Waypoint: drawn presentations. To port, delete this once a router presents the
// demo, and Waypoint draws it.
//
// Conformances:
// - `ViewModifier`, so `MainTabView` gives it to the stack.
package struct LabDemoCover: ViewModifier {
    package let account: AccountCoordinator

    package init(
        account: AccountCoordinator
    ) {
        self.account = account
    }

    package func body(content: Content) -> some View {
        content.fullScreenCover(
            item: Binding(reading: account.labDemos.presentedDemo, writing: account.labDemos.syncDemo),
            onDismiss: account.labDemos.releaseDemo
        ) {
            account.labDemos.makeDemoFlow(for: $0)
        }
    }
}
