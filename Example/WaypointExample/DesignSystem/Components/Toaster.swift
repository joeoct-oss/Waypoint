//
//  Toaster.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import Observation
import SwiftUI

// Shows one toast at a time over a window's tabs, and hides it after a few seconds. A coordinator
// asks for a toast after a change the reader made, such as "Studio deleted"; each window has one
// toaster, which the main tabs draw.
//
// Conformances:
// - `Observable` (from `@Observable`), so the main tabs redraw when the toast changes.
@Observable
package final class Toaster {
    private static let duration = Duration.seconds(4)

    // `var` because `show(_:)` sets it and its timer clears it.
    package private(set) var toast: ToastContent?
    // `var` because each toast replaces the timer of the one before it.
    @ObservationIgnored private var timer: Task<Void, Never>?

    package init() {
        toast = nil
        timer = nil
    }

    package func show(_ toast: ToastContent) {
        self.toast = toast
        timer?.cancel()
        timer = Task { [weak self] in
            try? await Task.sleep(for: Self.duration)
            guard !Task.isCancelled else {
                return
            }
            self?.hide()
        }
    }

    private func hide() {
        toast = nil
    }
}

// What a toast says: what happened, and the outcome the call reported.
//
// Conformances:
// - `Equatable`, so the toast animates in and out when it changes.
package struct ToastContent: Equatable {
    package let title: String
    package let outcome: String
    // `success` for a change that went through, `warning` for one that was refused and
    // `error` for one that failed.
    package let tone: MessageTone

    package init(
        title: String,
        outcome: String,
        tone: MessageTone = .success
    ) {
        self.title = title
        self.outcome = outcome
        self.tone = tone
    }
}

// Draws a toaster's toast, or nothing. Taps pass through it to the screen under it.
package struct ToastView: View {
    package let toaster: Toaster

    package var body: some View {
        content
            .animation(.default, value: toaster.toast)
    }

    @ViewBuilder
    private var content: some View {
        if let toast = toaster.toast {
            makeToast(toast)
                .padding(Spacing.large)
                .allowsHitTesting(false)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .accessibilityIdentifier(Identifiers.toast)
        }
    }

    package init(toaster: Toaster) {
        self.toaster = toaster
    }

    private func makeToast(_ toast: ToastContent) -> OutcomeToast {
        switch toast.tone {
        case .error:
            return .failed(title: toast.title, outcome: toast.outcome)
        case .warning:
            return .refused(title: toast.title, outcome: toast.outcome)
        case .info, .success:
            return .success(title: toast.title, outcome: toast.outcome)
        }
    }
}
