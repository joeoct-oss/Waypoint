//
//  ProductsSheet.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import ExampleStore
import SwiftUI
import Waypoint

// Shop's or Search's sheets. `MainTabView` gives it to the stack around the tabs, since a sheet on
// the tab's root doesn't show while a pushed screen covers the root.
//
// Stand-in for Waypoint: drawn presentations. To port, delete this once Waypoint draws what the
// stack's router presents.
//
// Conformances:
// - `ViewModifier`, so `MainTabView` gives it to the stack.
package struct ProductsSheet: ViewModifier {
    package let products: ProductsCoordinator

    package init(
        products: ProductsCoordinator
    ) {
        self.products = products
    }

    package func body(content: Content) -> some View {
        content.sheet(
            isPresented: Binding(reading: products.isShowingSheet, writing: products.syncSheet),
            onDismiss: products.releaseSheet
        ) {
            products.makeSheetFlow()
        }
    }
}
