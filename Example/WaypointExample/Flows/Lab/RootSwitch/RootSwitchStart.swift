//
//  RootSwitchStart.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import WaypointCore

// What the root switch demo opens on: the login, the login of a run that also queues a call, or the
// tabs with the reader signed in.
//
// Conformances:
// - `Hashable`, so a Lab demo that carries it can be compared.
package enum RootSwitchStart: Hashable {
    case signIn
    case queuedCall
    case signOut
    case expiredSession

    package var opensTabs: Bool {
        self == .signOut || self == .expiredSession
    }

    package var tab: DemoTab {
        self == .signOut ? .account : .shop
    }
}

// What fills the demo's window: the login, or the tabs of a signed-in reader.
//
// Conformances:
// - `Equatable`, so the switch between the two animates.
package enum RootSwitchRoot: Equatable {
    case login
    case tabs
}

// What the demo presents over its tabs.
//
// Conformances:
// - `Equatable`, so the demo can tell which sheet it shows.
package enum RootSwitchSheet: Equatable {
    case whatsNew
    case details
}

// What's new, presented while the tabs still change.
//
// Conformances:
// - `TrackableScreen`, a `Route` the journey log names "What's new".
package struct WhatsNewRoute: TrackableScreen {
    package static let screenName = "What's new"
}
