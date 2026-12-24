//
//  Session.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleStore
import Observation

// Who is signed in, shared by every window. It saves the account to the local store, so the
// reader stays signed in between launches.
//
// Conformances:
// - `Observable` (from `@Observable`), so Account redraws when the reader signs in or out.
@Observable
package final class Session {
    private let store: LocalStore
    // `var` because `signIn(_:)` and `signOut()` change it.
    package private(set) var account: Account?

    // `var` because `expire()` sets it and signing in or out clears it. The account stays, so the
    // screens keep what they show until the reader signs in again.
    package private(set) var isExpired: Bool

    package var isSignedIn: Bool {
        account != nil
    }

    package init(store: LocalStore) {
        self.store = store
        account = store.account
        isExpired = false
    }

    package func signIn(_ account: Account) {
        self.account = account
        isExpired = false
        store.account = account
    }

    // Ends the session as the server would, so the next request answers 401.
    package func expire() {
        isExpired = isSignedIn
    }

    package func signOut() {
        account = nil
        isExpired = false
        store.account = nil
    }
}
