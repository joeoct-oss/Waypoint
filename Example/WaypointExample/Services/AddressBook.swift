//
//  AddressBook.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleStore
import Observation

// The reader's saved delivery addresses, shared by checkout and Account, Addresses. The local store
// keeps them between launches, and a fresh install starts with the two samples.
//
// Conformances:
// - `Observable` (from `@Observable`), so checkout and Account redraw when an address
//   changes.
@Observable
package final class AddressBook {
    private let store: LocalStore
    // `var` because `add(_:)`, `update(_:)` and `delete(_:)` change it, and `reload()` reads it
    // again after Clear all data.
    package private(set) var addresses: [Address]

    package init(store: LocalStore) {
        self.store = store
        addresses = store.addresses ?? Address.samples
    }

    package func add(_ address: Address) {
        addresses.append(address)
        store.addresses = addresses
    }

    // Replaces the address with the same id, where it stands in the list.
    package func update(_ address: Address) {
        addresses = addresses.map { saved in saved.id == address.id ? address : saved }
        store.addresses = addresses
    }

    package func delete(_ address: Address) {
        addresses.removeAll { saved in saved.id == address.id }
        store.addresses = addresses
    }

    package func reload() {
        addresses = store.addresses ?? Address.samples
    }
}
