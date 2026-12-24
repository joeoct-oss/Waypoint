//
//  FilterPopover.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import SwiftUI
import Waypoint

// The filters over the button that opens them (SH-09): a popover on a wide window, such as an
// iPad's. On a narrow one `ProductsSheet` shows the same filters as a sheet. Either way the stack's
// router presents them, so Apply, a tap outside and a swipe close them alike.
//
// Stand-in for Waypoint: popovers. To port, delete this, present the filters with a popover style
// and name the button as its anchor.
//
// Conformances:
// - `ViewModifier`, so the toolbar gives it to the Filter button.
package struct FilterPopover: ViewModifier {
    // Wide enough for the price slider and its text.
    private static let size = CGSize(width: 360, height: 320)

    package let products: ProductsCoordinator
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var isShowing: Bool {
        products.showsFilters && sizeClass == .regular
    }

    package func body(content: Content) -> some View {
        content.popover(isPresented: Binding(reading: isShowing, writing: products.syncSheet)) {
            products.makeSheetFlow()
                .frame(width: Self.size.width, height: Self.size.height)
                .onDisappear(perform: products.releaseClosedSheet)
        }
    }
}
