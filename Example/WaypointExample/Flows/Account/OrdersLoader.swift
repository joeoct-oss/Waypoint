//
//  OrdersLoader.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import ExampleNavigation
import ExampleServices

// Asks the server for the reader's orders. When the session ended there meanwhile (AU-08), the
// request answers 401: Orders stays where it is, sign in opens over it, and once the reader signed
// in the same request runs again. The orders themselves are on the device, so this request only
// checks the session.
package final class OrdersLoader {
    private let session: Session
    private let events: EventLog
    private let toaster: Toaster
    private let gate: any SessionAccountGating

    // Whether the last request found the session ended and the reader hasn't signed in since.
    package var isSessionEnded: Bool {
        session.isExpired
    }

    package init(dependencies: AccountDependencies) {
        session = dependencies.session
        events = dependencies.tools.events
        toaster = dependencies.toaster
        gate = dependencies.gate
    }

    package func load() {
        guard session.isExpired else {
            return
        }
        events.note("GET /orders answered 401, the session ended", outcome: .failed)
        gate.showSignIn(for: .expiredSession) { [weak self] in
            self?.loadAgain()
        }
    }

    // Settings' "End the session on the server": the next request answers 401.
    package func expireSession() {
        session.expire()
        let toast = ToastContent(
            title: "Session ended on the server",
            outcome: "the next request for your orders answers 401"
        )
        toaster.show(toast)
    }

    private func loadAgain() {
        events.note("GET /orders ran again after sign in")
        load()
    }
}
