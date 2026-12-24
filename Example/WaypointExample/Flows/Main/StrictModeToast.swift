//
//  StrictModeToast.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import ExampleServices
import SwiftUI

// Shows each call strict mode counted as a failure in a red toast over the tabs, with the file and
// line that made it.
//
// Conformances:
// - `ViewModifier`, so the main tabs put it on the stack every tab shares.
struct StrictModeToast: ViewModifier {
    let developer: DeveloperSettings
    let toaster: Toaster

    func body(content: Content) -> some View {
        content
            .onChange(of: developer.strictFailure) { _, failure in
                show(failure)
            }
    }

    private func show(_ failure: StrictFailure?) {
        guard let failure else {
            return
        }
        let toast = ToastContent(
            title: "Strict mode: counted as a failure",
            outcome: "\(failure.text) \(failure.callSite)",
            tone: .error
        )
        toaster.show(toast)
    }
}
