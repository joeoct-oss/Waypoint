//
//  UIKitStackCoordinator.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleStore
import WaypointCore

// A shop whose stack is UIKit's (MX-01): a UIKit list whose rows push SwiftUI products. One router
// holds the path of both kinds, so the back button, the swipe and the event log work the same
// across them.
//
// Conformances:
// - `StackCoordinating`, so Waypoint makes its router.
package final class UIKitStackCoordinator: StackCoordinating {
    private static let flowID = FlowID("labUIKitStack")

    private let catalog: any ProductCatalog
    private let navigation: NavigationConfiguration

    package var rootName: String {
        "Shop"
    }

    package var products: [Product] {
        catalog.products
    }

    package init(
        catalog: any ProductCatalog,
        navigation: NavigationConfiguration
    ) {
        self.catalog = catalog
        self.navigation = navigation
    }

    package func makeRouter() -> StackRouter {
        StackRouter(flow: Self.flowID, configuration: navigation)
    }

    package func registerDestinations(on router: StackRouter) {
        router.register(HostedProductRoute.self)
    }

    package func showProduct(_ product: Product) {
        router.push(HostedProductRoute(id: product.id))
    }

    // The product a route in the path shows.
    package func product(for route: AnyRoute) -> Product? {
        route.as(HostedProductRoute.self).flatMap { hosted in catalog.product(id: hosted.id) }
    }

    // Takes a back the navigation controller already made, so the path matches what it shows.
    package func keepScreens(_ count: Int) {
        let gone = router.state.path.count - count
        guard gone > 0 else {
            return
        }
        router.pop(count: gone)
    }
}

// A product drawn by SwiftUI inside the UIKit stack.
//
// Conformances:
// - `TrackableScreen`, a `Route` the journey log names "Hosted product".
struct HostedProductRoute: TrackableScreen {
    static let screenName = "Hosted product"
    static let publicLogFields: Set<String> = [
        "id"
    ]

    let id: Int
}
