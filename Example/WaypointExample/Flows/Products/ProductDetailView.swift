//
//  ProductDetailView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleNavigation
import ExampleStore
import SwiftUI

// A product: its illustration on a wide backdrop, name, price and description, its reviews, a
// related product the coordinator links to, Share and Save to the wish list in the bar, and Add to
// cart at the bottom, for guests and signed-in readers alike. Chips under the price give its
// rating, its stock and when it arrives. A product that sold out while the reader looked shows an
// alert instead of joining the cart (AL-02): Notify me is kept, and the page then says so.
//
// Stand-in for Waypoint: alerts. To port, delete `isSoldOut` and ask the stack's router to present
// the alert and return what the reader picked.
//
// Conformances:
// - `Related: View`: the link to the related product, which the coordinator draws.
package struct ProductDetailView<Related: View>: View {
    // Computed, because a generic type can't keep a static stored property.
    private static var rating: String {
        "4.8 out of 5"
    }

    private static var ratingChip: String {
        "★ 4.8 · 212 reviews"
    }

    package let product: Product
    package let stock: ProductStock
    package let onAddToCart: () -> Void
    package let onSave: () -> Void
    package let onShowSizeGuide: () -> Void
    package let related: Related

    // `var` because Add to cart sets it when the product is gone, and the alert clears it.
    @State private var isSoldOut = false
    // `var` because Notify me sets it, so the page confirms the alert at once.
    @State private var hasSetAlert = false

    // Whether the reader asked to hear about it, now or on an earlier visit.
    private var isAlertSet: Bool {
        stock.isAlertSet || hasSetAlert
    }

    package var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.large) {
                picture
                titles
                facts
                alertBanner
                Text(product.summary)
                    .font(Typography.body)
                    .foregroundStyle(Palette.textSecondary.color)
                reviewsRow
                sizeGuideButton
                relatedSection
            }
            .padding(Spacing.large)
        }
        .bottomActionBar { addButton }
        .toolbar { barItems }
        .alert("Out of stock", isPresented: $isSoldOut) {
            Button("Notify me", action: setAlert)
            Button("OK", role: .cancel) { }
        } message: {
            Text("\(product.name) sold out while you were looking. We can tell you when it is back.")
        }
    }

    // The chips on one line, or one under the other when the text is too large for that.
    private var facts: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.small) { chips }
            VStack(alignment: .leading, spacing: Spacing.small) { chips }
        }
    }

    @ViewBuilder
    private var chips: some View {
        FactChip(text: Self.ratingChip, tone: .info)
        if isAlertSet {
            FactChip(text: "Sold out", tone: .warning)
        } else {
            FactChip(text: "In stock", tone: .success)
            FactChip(text: "Arrives in 2 days", tone: .info)
        }
    }

    @ViewBuilder
    private var alertBanner: some View {
        if isAlertSet {
            MessageBanner(
                tone: .success,
                title: "We will tell you",
                detail: "You will hear from us when \(product.name) is back."
            )
            .accessibilityIdentifier(Identifiers.stockAlertSet)
        }
    }

    // Share and Save share one glass capsule in the bar.
    private var barItems: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            shareLink
            Button("Save", systemImage: "heart", action: onSave)
                .accessibilityIdentifier(Identifiers.productSave)
        }
    }

    // Shares the link the same pattern opens, so it leads back to this product.
    @ViewBuilder
    private var shareLink: some View {
        if let link = LinkPattern.sharedProduct.url(id: product.id) {
            ShareLink(
                item: link,
                subject: Text(product.name),
                message: Text("\(product.name) at Orbit Shop")
            )
            .accessibilityIdentifier(Identifiers.productShare)
        }
    }

    private var reviewsRow: some View {
        LabeledContent("Reviews") {
            Label(Self.rating, systemImage: "star.fill")
                .foregroundStyle(Palette.textSecondary.color)
        }
        .font(Typography.callout)
        .foregroundStyle(Palette.text.color)
        .padding(Spacing.medium)
        .background(Palette.surface.color, in: RoundedRectangle(cornerRadius: Radius.field))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(Identifiers.productReviews)
    }

    private var sizeGuideButton: some View {
        Button("Size guide", systemImage: "ruler", action: onShowSizeGuide)
            .font(Typography.callout)
            .accessibilityIdentifier(Identifiers.productSizeGuide)
    }

    private var relatedSection: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            Text("You might also like")
                .font(Typography.headline)
                .foregroundStyle(Palette.text.color)
            related
                .buttonStyle(.plain)
                .accessibilityIdentifier(Identifiers.relatedProduct)
        }
        .padding(.top, Spacing.large)
    }

    private var picture: some View {
        ProductIllustration(artwork: product.artwork, drawsBackdrop: false)
            .frame(maxWidth: .infinity)
            .frame(height: Size.productHero)
            .background(ProductBackdrop(artwork: product.artwork))
            .clipShape(RoundedRectangle(cornerRadius: Radius.banner))
    }

    private var titles: some View {
        VStack(alignment: .leading, spacing: Spacing.extraSmall) {
            Text(product.name)
                .font(Typography.title)
                .foregroundStyle(Palette.text.color)
            PriceText(product.price)
                .font(Typography.headline)
                .foregroundStyle(Palette.accent.color)
        }
    }

    private var addButton: some View {
        PrimaryActionButton(
            title: "Add to cart",
            identifier: Identifiers.addToCart,
            action: addToCart
        )
        .disabled(isAlertSet)
        .padding(Spacing.large)
    }

    package init(
        product: Product,
        stock: ProductStock,
        onAddToCart: @escaping () -> Void,
        onSave: @escaping () -> Void,
        onShowSizeGuide: @escaping () -> Void,
        @ViewBuilder related: () -> Related
    ) {
        self.product = product
        self.stock = stock
        self.onAddToCart = onAddToCart
        self.onSave = onSave
        self.onShowSizeGuide = onShowSizeGuide
        self.related = related()
    }

    private func addToCart() {
        guard stock.isInStock else {
            isSoldOut = true
            return
        }
        onAddToCart()
    }

    private func setAlert() {
        stock.onSetAlert()
        hasSetAlert = true
    }
}
