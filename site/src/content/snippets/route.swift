//
//  route.swift
//  Waypoint
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// Conformances:
// - Route, so it can be pushed, presented and saved.
struct ProductRoute: Route {
    let id: Int
}

func showProduct(id: Int) {
    navigator.push(ProductRoute(id: id))
}
