//
//  DetailPushFlowView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import SwiftUI
import Waypoint

// Draws the Detail push flow with its coordinator's own `view`, and the recovered toast over it.
package struct DetailPushFlowView: View {
    package let demo: DetailPushCoordinator

    package var body: some View {
        demo.view
            .overlay(alignment: .bottom) { toast }
            .animation(.default, value: demo.toast)
    }

    @ViewBuilder
    private var toast: some View {
        if let content = demo.toast {
            RecoveredToast(content: content)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}
