//
//  LocalStore.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleStore
import Foundation

// Everything the example app keeps between launches: the signed-in account, the accounts made on
// this device, the cart, the wish list, the saved addresses, the orders placed, the stock alerts
// asked for, the link that waits for sign in, the place to come back to and the developer settings.
// It lives in its own `UserDefaults` domain, so Clear all data in Settings removes all of it at
// once and leaves the system's own settings alone. The app uses `appDomain`; a test passes a domain
// of its own, so it never reads or changes the app's data.
package final class LocalStore {
    package static let appDomain = "dev.waypoint.example.data"

    private let domain: String
    private let defaults: UserDefaults

    package var account: Account? {
        get {
            defaults.data(forKey: Key.account.rawValue).flatMap(Self.decodeAccount)
        }
        set {
            defaults.set(newValue.flatMap(Self.encodeAccount), forKey: Key.account.rawValue)
        }
    }

    package var registeredEmails: [String] {
        get {
            defaults.stringArray(forKey: Key.registeredEmails.rawValue) ?? []
        }
        set {
            defaults.set(newValue, forKey: Key.registeredEmails.rawValue)
        }
    }

    package var cartProductIDs: [Int] {
        get {
            defaults.array(forKey: Key.cart.rawValue) as? [Int] ?? []
        }
        set {
            defaults.set(newValue, forKey: Key.cart.rawValue)
        }
    }

    package var wishlistProductIDs: [Int] {
        get {
            defaults.array(forKey: Key.wishlist.rawValue) as? [Int] ?? []
        }
        set {
            defaults.set(newValue, forKey: Key.wishlist.rawValue)
        }
    }

    // The orders placed on this device, newest first.
    package var placedOrders: [Order] {
        get {
            defaults.data(forKey: Key.placedOrders.rawValue).flatMap(Self.decodeOrders) ?? []
        }
        set {
            defaults.set(Self.encodeOrders(newValue), forKey: Key.placedOrders.rawValue)
        }
    }

    // The sold-out products the reader asked to hear about.
    package var stockAlertProductIDs: [Int] {
        get {
            defaults.array(forKey: Key.stockAlerts.rawValue) as? [Int] ?? []
        }
        set {
            defaults.set(newValue, forKey: Key.stockAlerts.rawValue)
        }
    }

    // `nil` until the reader saves an address, so a fresh install starts with the samples.
    package var addresses: [Address]? {
        get {
            defaults.data(forKey: Key.addresses.rawValue).flatMap(Self.decodeAddresses)
        }
        set {
            defaults.set(newValue.flatMap(Self.encodeAddresses), forKey: Key.addresses.rawValue)
        }
    }

    // The link a guest opened that waits for them to sign in.
    package var heldLink: HeldLink? {
        get {
            defaults.data(forKey: Key.heldLink.rawValue).flatMap(Self.decodeHeldLink)
        }
        set {
            defaults.set(newValue.flatMap(Self.encodeHeldLink), forKey: Key.heldLink.rawValue)
        }
    }

    // Where the reader was when the app went to the background, as `SavedPlace` encodes it.
    package var savedPlace: Data? {
        get {
            defaults.data(forKey: Key.savedPlace.rawValue)
        }
        set {
            defaults.set(newValue, forKey: Key.savedPlace.rawValue)
        }
    }

    package var developerPreferences: DeveloperPreferences {
        get {
            defaults.data(forKey: Key.developerPreferences.rawValue).flatMap(Self.decodePreferences) ?? .standard
        }
        set {
            defaults.set(Self.encodePreferences(newValue), forKey: Key.developerPreferences.rawValue)
        }
    }

    package init(domain: String = LocalStore.appDomain) {
        self.domain = domain
        defaults = UserDefaults(suiteName: domain) ?? .standard
    }

    private static func decodeAccount(_ data: Data) -> Account? {
        try? JSONDecoder().decode(Account.self, from: data)
    }

    private static func encodeAccount(_ account: Account) -> Data? {
        try? JSONEncoder().encode(account)
    }

    private static func decodeAddresses(_ data: Data) -> [Address]? {
        try? JSONDecoder().decode([Address].self, from: data)
    }

    private static func encodeAddresses(_ addresses: [Address]) -> Data? {
        try? JSONEncoder().encode(addresses)
    }

    private static func decodeOrders(_ data: Data) -> [Order]? {
        try? JSONDecoder().decode([Order].self, from: data)
    }

    private static func decodePreferences(_ data: Data) -> DeveloperPreferences? {
        try? JSONDecoder().decode(DeveloperPreferences.self, from: data)
    }

    private static func encodePreferences(_ preferences: DeveloperPreferences) -> Data? {
        try? JSONEncoder().encode(preferences)
    }

    private static func decodeHeldLink(_ data: Data) -> HeldLink? {
        try? JSONDecoder().decode(HeldLink.self, from: data)
    }

    private static func encodeHeldLink(_ link: HeldLink) -> Data? {
        try? JSONEncoder().encode(link)
    }

    private static func encodeOrders(_ orders: [Order]) -> Data? {
        try? JSONEncoder().encode(orders)
    }

    package func clearAll() {
        defaults.removePersistentDomain(forName: domain)
    }
}

extension LocalStore {
    // The keys the store saves under.
    //
    // Conformances:
    // - `String` raw values, so each key is its `UserDefaults` key.
    private enum Key: String {
        case account
        case registeredEmails
        case cart
        case wishlist
        case addresses
        case placedOrders
        case stockAlerts
        case heldLink
        case savedPlace
        case developerPreferences
    }
}
