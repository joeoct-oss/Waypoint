//
//  LinkPattern.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import Foundation

// The links the app opens, one per case, each written the way it reads. The same pattern matches a
// link and builds one to share, so a shared product opens the product it came from. `{id}` stands
// for a number.
//
// Stand-in for Waypoint: deep links. To port, delete this file and let each route declare its own
// patterns.
//
// Conformances:
// - `String` raw values, so each pattern is its own text.
// - `CaseIterable`, so matching and the Lab's link catalog go through every pattern.
package nonisolated enum LinkPattern: String, CaseIterable {
    case product = "myshop://product/{id}"
    case sharedProduct = "https://example.com/product/{id}"
    case reviews = "myshop://product/{id}/reviews"
    case cart = "https://example.com/cart"
    case order = "myshop://orders/{id}"
    case checkout = "myshop://checkout"

    private static let parameter = "{id}"

    // The route the pattern opens, as the link catalog names it.
    package var routeName: String {
        switch self {
        case .product, .sharedProduct:
            return "Shop.ProductRoute"
        case .reviews:
            return "Shop.ProductReviewsRoute, turned off"
        case .cart:
            return "Shop.ShopCartRoute"
        case .order:
            return "Account.AccountRoute.order"
        case .checkout:
            return "Checkout.CheckoutRoute"
        }
    }

    // The path a website lists for the pattern, with `*` for its number, or `nil` when only the
    // app's own scheme opens it.
    fileprivate var webPath: String? {
        guard rawValue.hasPrefix("https://"), let url = URL(string: text(id: "*")) else {
            return nil
        }
        return url.path()
    }

    private var segments: [String] {
        rawValue
            .replacingOccurrences(of: "://", with: "/")
            .split(separator: "/")
            .map { segment in String(segment) }
    }

    // What `url` opens: the first pattern with the same words in the same places.
    package static func match(_ url: URL) -> LinkMatch {
        let segments = segments(of: url)
        guard let pattern = allCases.first(where: { pattern in pattern.fits(segments) }) else {
            return .noPattern
        }
        guard let position = pattern.segments.firstIndex(of: parameter) else {
            return .link(pattern.makeLink(id: 0))
        }
        guard let id = Int(segments[position]) else {
            return .badNumber
        }
        return .link(pattern.makeLink(id: id))
    }

    // The scheme, the host and each part of the path.
    private static func segments(of url: URL) -> [String] {
        let start = [
            url.scheme ?? "",
            url.host() ?? "",
        ]
        return start + url.pathComponents.filter { component in component != "/" }
    }

    // The pattern's link for the number `id`.
    package func url(id: Int) -> URL? {
        URL(string: text(id: String(id)))
    }

    private func text(id: String) -> String {
        rawValue.replacingOccurrences(of: Self.parameter, with: id)
    }

    private func fits(_ parts: [String]) -> Bool {
        guard parts.count == segments.count else {
            return false
        }
        return zip(segments, parts).allSatisfy { expected, part in
            expected == Self.parameter || expected == part
        }
    }

    // `id` counts only for a pattern that has a number.
    private func makeLink(id: Int) -> AppLink {
        switch self {
        case .product, .sharedProduct:
            return .product(id)
        case .reviews:
            return .reviews(id)
        case .cart:
            return .cart
        case .order:
            return .order(id)
        case .checkout:
            return .checkout
        }
    }
}

// What a link matched: a place in the app, no pattern at all, or a pattern whose `{id}` isn't a
// number.
//
// Conformances:
// - `Equatable`, so two results can be compared.
package nonisolated enum LinkMatch: Equatable {
    case link(AppLink)
    case noPattern
    case badNumber
}

// The file a website serves so iOS opens its links in the app, made from the same patterns that
// open them.
//
// Conformances:
// - `Encodable`, so it becomes the JSON of `apple-app-site-association`.
package nonisolated struct AppLinksFile: Encodable {
    private struct Links: Encodable {
        let details: [Detail]
    }

    private struct Detail: Encodable {
        let appIDs: [String]
        let components: [[String: String]]
    }

    private static let appID = "TEAMID.dev.waypoint.example"

    // The file as readable JSON.
    package static var json: String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        guard let data = try? encoder.encode(AppLinksFile()) else {
            return ""
        }
        return String(bytes: data, encoding: .utf8) ?? ""
    }

    private let applinks: Links

    package init() {
        let paths = LinkPattern.allCases.compactMap { pattern in pattern.webPath }
        let appIDs = [Self.appID]
        let details = [
            Detail(
                appIDs: appIDs,
                components: paths.map { path in ["/": path] }
            )
        ]
        applinks = Links(details: details)
    }
}
