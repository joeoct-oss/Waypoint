//
//  EditAddressRoute.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import WaypointCore

// The form for a saved address, presented as a sheet over Addresses by the account's router. It
// names the address by its label, and the coordinator keeps the draft.
//
// Conformances:
// - `TrackableScreen`, a `Route` the journey log names "Edit address".
package struct EditAddressRoute: TrackableScreen {
    package static let screenName = "Edit address"

    package let addressID: String
}
