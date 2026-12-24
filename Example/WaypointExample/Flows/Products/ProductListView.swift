//
//  ProductListView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleStore
import SwiftUI

// Shop: the "Nebula nights" banner, the first two of `products` picked as cards, then the rest as
// rows. Filter and Wish list are `ShopToolbar`, which the main tabs put in the navigation bar. The
// screen reports each choice.
package struct ProductListView: View {
    private static let pickedCount = 2

    package let products: [Product]
    package let cart: [Product]
    package let onGoToCart: () -> Void
    package let onSelect: (Product) -> Void
    package let onSelectCollection: (ProductCollection) -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    // The two cards side by side, or one under the other when the text is too large for that.
    private var pickedLayout: AnyLayout {
        guard typeSize.isAccessibilitySize else {
            return AnyLayout(HStackLayout(alignment: .top, spacing: Spacing.medium))
        }
        return AnyLayout(VStackLayout(spacing: Spacing.medium))
    }

    private var picked: [Product] {
        Array(products.prefix(Self.pickedCount))
    }

    private var newThisWeek: [Product] {
        Array(products.dropFirst(Self.pickedCount))
    }

    package var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.large) {
                Text("Small things for long nights")
                    .font(Typography.callout)
                    .foregroundStyle(Palette.textTertiary.color)
                cartCard
                CollectionBanner(collection: .nebulaNights) { onSelectCollection(.nebulaNights) }
                pickedSection
                newSection
            }
            .padding(.horizontal, Spacing.large)
            .padding(.bottom, Spacing.large)
        }
        .background(Palette.background.color)
        .accessibilityIdentifier(Identifiers.productList)
    }

    // "Your cart is waiting", while the cart has products.
    @ViewBuilder
    private var cartCard: some View {
        if let first = cart.first {
            CartWaitingCard(
                first: first,
                count: cart.count,
                onGoToCart: onGoToCart
            )
        }
    }

    private var pickedSection: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            ShopSectionHeader(title: "Picked for you")
            pickedLayout {
                ForEach(picked) { product in
                    ProductCard(product: product) { onSelect(product) }
                }
            }
        }
    }

    private var newSection: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            ShopSectionHeader(title: "New this week")
            ProductRowCard(products: newThisWeek, onSelect: onSelect)
        }
    }
}

// Shop's Wish list and Filter buttons. The main tabs show them in the navigation bar while Shop is
// selected, since the tab roots share the bar of the one stack around the tabs. On a wide window
// the filters open as a popover from the Filter button (SH-09).
//
// Conformances:
// - `ToolbarContent`, so the main tabs can put it in their toolbar.
package struct ShopToolbar: ToolbarContent {
    package let onFilter: () -> Void
    package let onWishlist: () -> Void
    package let filters: FilterPopover

    package var body: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button("Wish list", systemImage: "heart", action: onWishlist)
                .accessibilityIdentifier(Identifiers.shopWishlist)
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button("Filter", systemImage: "line.3.horizontal.decrease", action: onFilter)
                .accessibilityIdentifier(Identifiers.filterButton)
                .modifier(filters)
        }
    }
}

// A section's small uppercase title on Shop.
package struct ShopSectionHeader: View {
    package let title: String

    package var body: some View {
        Text(title)
            .capsLabel()
            .padding(.horizontal, Spacing.extraSmall)
            .accessibilityAddTraits(.isHeader)
    }
}

// Products as rows inside one card, divided by hairlines, for screens that scroll on their own
// instead of using a list.
package struct ProductRowCard: View {
    package let products: [Product]
    package let onSelect: (Product) -> Void

    package var body: some View {
        VStack(spacing: 0) {
            ForEach(products) { product in
                makeRow(for: product)
            }
        }
        .padding(.horizontal, Spacing.large)
        .background(Palette.surface.color, in: RoundedRectangle(cornerRadius: Radius.card))
        .overlay(border)
    }

    private var border: some View {
        RoundedRectangle(cornerRadius: Radius.card)
            .strokeBorder(Palette.line.color)
    }

    @ViewBuilder
    private func makeRow(for product: Product) -> some View {
        RowButton {
            onSelect(product)
        } label: {
            ProductRowContent(product: product, detail: product.category)
        }
        .buttonStyle(.plain)
        .foregroundStyle(Palette.text.color)
        .accessibilityIdentifier(Identifiers.product(id: product.id))
        if product != products.last {
            Divider()
                .overlay(Palette.line.color)
        }
    }
}

// Shop's "Your cart is waiting" card: the cart's first product, how many more there are, and Go to
// cart, which the card only reports.
package struct CartWaitingCard: View {
    package let first: Product
    package let count: Int
    package let onGoToCart: () -> Void

    private var summary: String {
        count > 1 ? "\(first.name) and \(count - 1) more" : first.name
    }

    package var body: some View {
        HStack(spacing: Spacing.medium) {
            IconTile(
                symbolName: "cart",
                size: Size.rowIcon,
                tint: Palette.brand,
                fill: Palette.brandSubtle
            )
            VStack(alignment: .leading, spacing: 2) {
                Text("Your cart is waiting")
                    .font(Typography.headline)
                    .foregroundStyle(Palette.text.color)
                Text(summary)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.textTertiary.color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button("Go to cart", action: onGoToCart)
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .accessibilityIdentifier(Identifiers.goToCart)
        }
        .padding(Spacing.large)
        .background(Palette.surface.color, in: RoundedRectangle(cornerRadius: Radius.card))
        .overlay(RoundedRectangle(cornerRadius: Radius.card).strokeBorder(Palette.line.color))
    }
}
