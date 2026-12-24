//
//  ProductsCoordinator+Sheets.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import ExampleNavigation
import SwiftUI
import Waypoint

// The sheets the products stack presents: the filters, the saved sheet, the wish list and the size
// guide, and the toolbar that opens the first and the third.
extension ProductsCoordinator {
    // Shop's Filter and Wish list, for the main tabs' navigation bar.
    package func makeShopToolbar() -> ShopToolbar {
        ShopToolbar(
            onFilter: { self.showFilters() },
            onWishlist: { self.openWishlist() },
            filters: FilterPopover(products: self)
        )
    }

    package func showFilters() {
        showSheet(
            .filters,
            route: FilterRoute(),
            style: AppSheets.filters
        )
    }

    package func showSaved() {
        showSheet(
            .saved,
            route: SavedRoute(),
            style: AppSheets.saved
        )
    }

    package func showSizeGuide() {
        showSheet(
            .sizeGuide,
            route: SizeGuideRoute(),
            style: AppSheets.sizeGuide
        )
    }

    // Drops the popover's router once it has gone. While the window changes its width the filters
    // move from the popover to the sheet, which still needs it.
    package func releaseClosedSheet() {
        guard !isShowingSheet else {
            return
        }
        releaseSheet()
    }

    // The presented sheet, with the accounts flow over it when the wish list asked a guest to sign
    // in.
    @ViewBuilder
    package func makeSheetFlow() -> some View {
        if let sheetRouter = sheet.router, let presentedSheet = sheet.sheet {
            WaypointStack(sheetRouter) {
                makeSheetScreen(for: presentedSheet)
            }
            .sheetOptions(sheet.options)
            .sheet(
                isPresented: Binding(reading: gate.isShowingAuth(over: sheetRouter), writing: gate.syncAuth),
                onDismiss: { self.gate.finishAuth(over: sheetRouter) }
            ) {
                self.makeAuthFlow(over: sheetRouter)
            }
        }
    }

    @ViewBuilder
    private func makeSheetScreen(for sheet: ProductSheet) -> some View {
        switch sheet {
        case .filters:
            makeFiltersFlow()
        case .saved:
            makeSavedFlow()
        case .wishlist:
            makeWishlistFlow()
        case .sizeGuide:
            makeSizeGuideFlow()
        }
    }

    // The UIKit screen brings its own bar, so the stack's stays hidden.
    private func makeSizeGuideFlow() -> some View {
        factory.makeSizeGuide(onDone: { self.dismissSheet() })
            .ignoresSafeArea()
            .toolbar(.hidden, for: .navigationBar)
    }

    private func makeFiltersFlow() -> some View {
        factory.makeFilters(onApply: { self.dismissSheet() })
    }

    private func makeSavedFlow() -> some View {
        factory.makeSaved(onViewWishlist: { self.showWishlist() })
    }

    @ViewBuilder
    private func makeWishlistFlow() -> some View {
        if let wishlist {
            wishlist.root
        }
    }

    @ViewBuilder
    private func makeAuthFlow(over sheetRouter: StackRouter) -> some View {
        if let authFlow = gate.authFlow(over: sheetRouter) {
            authFlow
                .sheetOptions(gate.authSheetOptions)
        }
    }
}
