//
//  PlaceKeeper.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleAccount
import ExampleDesignSystem
import ExampleNavigation
import ExampleProducts
import ExampleServices
import ExampleStore
import Foundation
import Observation
import WaypointCore

// Saves the window's place when the app goes to the background, and brings the reader back to it at
// the next launch, in one transaction. A route this version doesn't have, a product that is gone
// and a screen that needs an account a guest doesn't have are left out, and a toast names them.
// Checkout comes back only when the restoration tool's switch says so.
//
// Conformances:
// - `Observable` (from `@Observable`), so the restoration tool redraws when a place is saved.
// - `PlaceKeeping`, so the Lab uses it without naming this type.
@Observable
final class PlaceKeeper: PlaceKeeping {
    private static let olderRoutes = [
        #"{"route": "Shop.WishlistRoute", "value": { }}"#,
        #"{"route": "Shop.CartRoute", "value": { }}"#,
    ]

    private let services: PlaceServices
    private let toaster: Toaster
    // `var` because a launch into a restoration demo asks for a relaunch before the app can do one.
    private(set) var awaitsRelaunch: Bool
    // `var` because each save replaces it.
    private var savedPlace: Data?
    // `var` because the main tabs connect once they exist. Weak, since they own the keeper.
    @ObservationIgnored private weak var main: MainCoordinator?
    // `var` because the app coordinator sets it once it shows the main tabs.
    @ObservationIgnored private var onRelaunch: (() -> Void)?

    var savedLines: [String] {
        guard let savedPlace, let place = SavedPlace.decode(savedPlace) else {
            return []
        }
        let header = [
            "version \(place.version) · \(savedPlace.count) bytes",
            "tabs \(place.tab)",
        ]
        let checkout = place.hasCheckout ? ["Checkout fullScreenCover"] : []
        return header + place.routes.map(line) + checkout
    }

    // The first product, as a place saves it.
    private var lampRoutes: [String] {
        services.catalog.products.prefix(1).compactMap { product in
            PlaceRoutes.encode(AnyRoute(ProductRoute(id: product.id)))
        }
    }

    init(
        services: PlaceServices,
        toaster: Toaster
    ) {
        self.services = services
        self.toaster = toaster
        awaitsRelaunch = false
        savedPlace = services.store.savedPlace
        main = nil
        onRelaunch = nil
    }

    func connect(to main: MainCoordinator) {
        self.main = main
    }

    func setRelaunch(_ onRelaunch: @escaping () -> Void) {
        self.onRelaunch = onRelaunch
    }

    // Saves the place as the app goes to the background, unless the restoration tool turned it off.
    func saveInBackground() {
        guard services.developer.preferences.savesPlace else {
            return
        }
        saveNow()
    }

    func saveNow() {
        guard let main else {
            return
        }
        let place = SavedPlace(
            tab: main.router.selection.rawValue,
            routes: main.sharedStack.state.path.compactMap(PlaceRoutes.encode),
            hasCheckout: main.cart.isCheckingOut && main.cart.placedOrder == nil
        )
        save(place)
    }

    func saveSample(_ sample: PlaceSample) {
        switch sample {
        case .checkout:
            save(makeCheckoutPlace())
        case .olderVersion:
            save(makeOlderPlace())
        }
    }

    func relaunch() {
        guard let onRelaunch else {
            awaitsRelaunch = true
            return
        }
        onRelaunch()
    }

    // Brings the reader back to the saved place. A shop left at its root says nothing.
    func restore() {
        guard let main, let savedPlace, let place = SavedPlace.decode(savedPlace) else {
            return
        }
        guard let tab = MainTab(rawValue: place.tab) else {
            return
        }
        let routes = place.routes.map(PlaceRoutes.decode).map(checked)
        let kept = routes.compactMap { route in route.keptRoute }
        let dropped = routes.compactMap { route in route.droppedName }
        let opensCheckout = place.hasCheckout && services.developer.preferences.bringsBackSheets
        guard tab != .shop || !routes.isEmpty || place.hasCheckout else {
            return
        }
        let hasCheckout = main.restore(tab: tab, path: kept, opensCheckout: opensCheckout)
        report(
            dropped: dropped,
            skipsCheckout: place.hasCheckout && !hasCheckout,
            place: "\(tab.rawValue) · \(kept.count) screens"
        )
    }

    private func save(_ place: SavedPlace) {
        savedPlace = place.encoded()
        services.store.savedPlace = savedPlace
    }

    private func makeCheckoutPlace() -> SavedPlace {
        let cart = PlaceRoutes.encode(AnyRoute(ShopCartRoute()))
        return SavedPlace(
            tab: MainTab.shop.rawValue,
            routes: lampRoutes + (cart.map { route in [route] } ?? []),
            hasCheckout: true
        )
    }

    private func makeOlderPlace() -> SavedPlace {
        SavedPlace(
            tab: MainTab.shop.rawValue,
            routes: lampRoutes + Self.olderRoutes,
            hasCheckout: false
        )
    }

    // One route of the saved place, with its values left out.
    private func line(for json: String) -> String {
        switch PlaceRoutes.decode(json) {
        case .kept(let route):
            return "  \(route)"
        case .dropped(let name):
            return "  \(name), not in this version"
        }
    }

    // Leaves out a product that is gone, and a guest's screens that need an account.
    private func checked(_ route: PlaceRoute) -> PlaceRoute {
        guard case .kept(let kept) = route else {
            return route
        }
        if let product = kept.as(ProductRoute.self), services.catalog.product(id: product.id) == nil {
            return .dropped("Product \(product.id)")
        }
        if let account = kept.as(AccountRoute.self), account.needsAccount, !services.session.isSignedIn {
            return .dropped(account.title)
        }
        return route
    }

    private func report(
        dropped: [String],
        skipsCheckout: Bool,
        place: String
    ) {
        services.events.note("restore \(place), dropped \(dropped.count), origin=restoration")
        guard dropped.isEmpty else {
            showDropped(dropped)
            return
        }
        guard !skipsCheckout else {
            showSkippedCheckout()
            return
        }
        toaster.show(ToastContent(title: "Restored where you left", outcome: "\(place) · origin=restoration"))
    }

    private func showDropped(_ dropped: [String]) {
        let names = dropped.joined(separator: ", ")
        let toast = ToastContent(
            title: "Restored partly",
            outcome: "Not in this version: \(names). \(dropped.count) dropped, the rest came back.",
            tone: .warning
        )
        toaster.show(toast)
    }

    private func showSkippedCheckout() {
        let reason =
            services.developer.preferences.bringsBackSheets
            ? "It needs an account and something in the cart."
            : "Sheets and covers are off."
        let toast = ToastContent(
            title: "Checkout was not brought back",
            outcome: "\(reason) The tab and its screens came back."
        )
        toaster.show(toast)
    }
}

extension PlaceRoute {
    fileprivate var keptRoute: AnyRoute? {
        guard case .kept(let route) = self else {
            return nil
        }
        return route
    }

    fileprivate var droppedName: String? {
        guard case .dropped(let name) = self else {
            return nil
        }
        return name
    }
}

// What the keeper reads and writes: the saved place, who is signed in, the shop's products, the
// restoration tool's switches and the event log.
struct PlaceServices {
    let store: LocalStore
    let session: Session
    let catalog: any ProductCatalog
    let developer: DeveloperSettings
    let events: EventLog
}
