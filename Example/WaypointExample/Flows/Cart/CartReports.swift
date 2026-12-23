//
//  CartReports.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleStore

// What the Cart tab reports to the main tabs: Keep shopping, which opens Shop, and View order on
// Order placed, which opens the order in Account.
package struct CartReports {
    package let onShopMore: () -> Void
    package let onViewOrder: (Order) -> Void

    package init(
        onShopMore: @escaping () -> Void,
        onViewOrder: @escaping (Order) -> Void
    ) {
        self.onShopMore = onShopMore
        self.onViewOrder = onViewOrder
    }
}
