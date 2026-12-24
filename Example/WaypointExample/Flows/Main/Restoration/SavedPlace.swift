//
//  SavedPlace.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleAccount
import ExampleProducts
import ExampleStore
import Foundation
import WaypointCore

// Where the reader was: the tab, the screens above its root, and whether checkout was open. Each
// route is saved on its own, under its key, so one this version doesn't have is left out and the
// rest still comes back.
//
// Stand-in for Waypoint: state restoration. To port, delete this folder and save the root router's
// own snapshot.
//
// Conformances:
// - `Codable`, so the local store can save it.
nonisolated struct SavedPlace: Codable {
    // The version this app writes. A place with any other version is dropped.
    static let currentVersion = 1

    let version: Int
    let tab: String
    // Each route's JSON: its key and its value.
    let routes: [String]
    let hasCheckout: Bool

    init(
        tab: String,
        routes: [String],
        hasCheckout: Bool
    ) {
        version = Self.currentVersion
        self.tab = tab
        self.routes = routes
        self.hasCheckout = hasCheckout
    }

    static func decode(_ data: Data) -> SavedPlace? {
        guard let place = try? JSONDecoder().decode(SavedPlace.self, from: data) else {
            return nil
        }
        return place.version == currentVersion ? place : nil
    }

    func encoded() -> Data? {
        try? JSONEncoder().encode(self)
    }
}

// Turns the routes a place holds into JSON and back, by the keys of the routes the main stack
// pushes, their former keys included.
enum PlaceRoutes {
    private static let registry = RouteRegistry.strict
        .registering(ProductRoute.self)
        .registering(CollectionRoute.self)
        .registering(ShopCartRoute.self)
        .registering(AccountRoute.self)

    // What is wrong with the routes' keys, such as two routes that claim one former key.
    static var problems: [RouteDecodingError] {
        registry.problems
    }

    static func encode(_ route: AnyRoute) -> String? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        guard let data = try? encoder.encode(route) else {
            return nil
        }
        return String(bytes: data, encoding: .utf8)
    }

    // The route, or the name of one this version doesn't have.
    static func decode(_ json: String) -> PlaceRoute {
        let decoder = JSONDecoder()
        decoder.userInfo[.routeRegistry] = registry
        do {
            return .kept(try decoder.decode(AnyRoute.self, from: Data(json.utf8)))
        } catch RouteDecodingError.unknownRouteKey(let key) {
            return .dropped(key.rawValue)
        } catch RouteDecodingError.invalidPayload(let key) {
            return .dropped(key.rawValue)
        } catch {
            return .dropped("A route")
        }
    }
}

// A saved route once it is read again: it comes back, or it is left out, by its name.
enum PlaceRoute {
    case kept(AnyRoute)
    case dropped(String)
}
