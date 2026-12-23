//
//  CartView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleStore
import SwiftUI

// The cart (MA-02): its products, the subtotal, shipping and total, with Check out at the bottom.
// An empty cart says so and offers Browse the shop instead. The screen reports each choice.
package struct CartView: View {
    package let products: [Product]
    package let onCheckout: () -> Void
    package let onShopMore: () -> Void

    package init(
        products: [Product],
        onCheckout: @escaping () -> Void,
        onShopMore: @escaping () -> Void
    ) {
        self.products = products
        self.onCheckout = onCheckout
        self.onShopMore = onShopMore
    }

    package var body: some View {
        if products.isEmpty {
            emptyState
        } else {
            contents
        }
    }

    private var contents: some View {
        List {
            Section {
                ForEach(products) { product in
                    ProductRow(
                        product: product,
                        detail: "Qty 1",
                        onSelect: onShopMore
                    )
                }
            }
            Section {
                makePriceLine("Subtotal", amount: Product.total(of: products))
                LabeledContent("Shipping", value: "Free")
                makePriceLine("Total", amount: Product.total(of: products))
                    .font(Typography.headline)
                Button("Keep shopping", action: onShopMore)
            }
        }
        .exampleList()
        .bottomActionBar { checkoutButton }
    }

    private var emptyState: some View {
        let browse = StatusAction(
            title: "Browse the shop",
            identifier: Identifiers.browseShop,
            onSelect: onShopMore
        )
        return StatusView(
            symbolName: "cart",
            title: "Your cart is empty",
            message: "Products you add show up here.",
            action: browse
        )
        .background(Palette.background.color)
        .accessibilityIdentifier(Identifiers.cartEmpty)
    }

    private var checkoutButton: some View {
        PrimaryActionButton(
            title: "Check out",
            identifier: Identifiers.checkout,
            action: onCheckout
        )
        .padding(Spacing.large)
    }

    private func makePriceLine(_ title: String, amount: Decimal) -> some View {
        LabeledContent(title) {
            PriceText(amount, showsCents: true)
        }
    }
}
