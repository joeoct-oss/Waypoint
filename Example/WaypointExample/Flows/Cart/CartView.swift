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
// A swipe on a product offers Remove, which asks first (AL-01). An empty cart says so and offers
// Browse the shop instead. The screen reports each choice.
//
// Stand-in for Waypoint: alerts. To port, delete `removal` and ask the cart's router to present the
// alert and return what the reader picked.
package struct CartView: View {
    package let products: [Product]
    package let onRemove: (Product) -> Void
    package let onCheckout: () -> Void
    package let onShopMore: () -> Void

    // `var` because Remove sets the product to ask about, and the alert clears it.
    @State private var removal: Product?

    private var isAskingToRemove: Binding<Bool> {
        Binding(reading: removal != nil) { isAsking in
            removal = isAsking ? removal : nil
        }
    }

    private var removalTitle: String {
        "Remove \(removal?.name ?? "this product") from your cart?"
    }

    package init(
        products: [Product],
        onRemove: @escaping (Product) -> Void,
        onCheckout: @escaping () -> Void,
        onShopMore: @escaping () -> Void
    ) {
        self.products = products
        self.onRemove = onRemove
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
                    .swipeActions { makeRemoveButton(for: product) }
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
        .alert(removalTitle, isPresented: isAskingToRemove, presenting: removal) { product in
            Button("Remove", role: .destructive) { onRemove(product) }
            Button("Cancel", role: .cancel) { }
        }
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

    // Not a destructive role, which would take the row away before the reader confirmed.
    private func makeRemoveButton(for product: Product) -> some View {
        Button("Remove", systemImage: "trash") { removal = product }
            .tint(Palette.error.color)
            .accessibilityIdentifier(Identifiers.removeFromCart)
    }

    private func makePriceLine(_ title: String, amount: Decimal) -> some View {
        LabeledContent(title) {
            PriceText(amount, showsCents: true)
        }
    }
}
