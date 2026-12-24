//
//  LinkReceiving.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import Foundation

// The window's link inbox, as a feature sees it: it takes links and notifications, and says what
// the last one did and which one still waits. `LinkInbox` is the app's.
//
// Conformances:
// - `AnyObject`, so every feature shares the window's one inbox, and reading it follows it.
package protocol LinkReceiving: AnyObject {
    // What the last link did, or `nil` before the first one.
    var report: LinkReport? { get }

    // The link that waits until a screen the router didn't present has closed.
    var waiting: AppLink? { get }

    var screenPolicy: ScreenPolicy { get }

    // Takes a link from outside the app, or from another screen of it.
    func receive(_ url: URL)

    // Takes a link the reader typed in the link tester, which shows a refused one itself.
    func receive(typed text: String)

    // Takes the JSON of a notification the reader tapped.
    func receive(notification json: String)

    func setScreenPolicy(_ policy: ScreenPolicy)
}

// What a link did: opened something, or was refused and changed nothing.
//
// Conformances:
// - `Equatable`, so two reports can be compared.
package nonisolated struct LinkReport: Equatable {
    package let isRefused: Bool
    package let title: String
    package let detail: String

    package init(
        isRefused: Bool,
        title: String,
        detail: String
    ) {
        self.isRefused = isRefused
        self.title = title
        self.detail = detail
    }
}

// What a link does while a screen the router didn't present is up, such as the share sheet: wait
// until it closes, or close it first.
//
// Stand-in for Waypoint: the policy for screens Waypoint didn't present. To port, delete this and
// set the policy on the navigation configuration.
//
// Conformances:
// - `CaseIterable`, so the link tester lists both.
// - `Hashable` (from having no associated values), so a picker can select one.
package nonisolated enum ScreenPolicy: CaseIterable {
    case wait
    case dismissFirst

    package var title: String {
        switch self {
        case .wait:
            return "Wait for it"
        case .dismissFirst:
            return "Close it first"
        }
    }
}
