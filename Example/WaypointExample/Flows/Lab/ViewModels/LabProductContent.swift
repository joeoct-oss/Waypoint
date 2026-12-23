//
//  LabProductContent.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleStore
import SwiftUI

// The demo product page every navigation style draws: the Orbit Lamp, a note on who pushes, and
// Reviews (when the style shows them) and Add to cart at the bottom. The content only reports taps;
// each style's view decides what a tap does.
package struct LabProductContent: View {
    package static let product = Product.all[0]

    package let note: String
    package let detail: String
    package let isLoadingReviews: Bool
    package let onReviews: (() -> Void)?
    package let onAddToCart: () -> Void

    package var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.large) {
                picture
                titles
                LabNote(title: note, detail: detail)
            }
            .padding(Spacing.large)
        }
        .background(Palette.background.color)
        .accessibilityIdentifier(Identifiers.labDemoProduct)
        .bottomActionBar { buttons }
    }

    private var picture: some View {
        ProductIllustration(artwork: Self.product.artwork, drawsBackdrop: false)
            .frame(maxWidth: .infinity)
            .frame(height: Size.productHero)
            .background(ProductBackdrop(artwork: Self.product.artwork))
            .clipShape(RoundedRectangle(cornerRadius: Radius.banner))
    }

    private var titles: some View {
        VStack(alignment: .leading, spacing: Spacing.extraSmall) {
            Text(Self.product.name)
                .font(Typography.title)
            PriceText(Self.product.price)
                .font(Typography.headline)
                .foregroundStyle(Palette.accent.color)
            Text(Self.product.summary)
                .font(Typography.body)
                .foregroundStyle(Palette.textSecondary.color)
        }
        .foregroundStyle(Palette.text.color)
    }

    private var buttons: some View {
        HStack(spacing: Spacing.medium) {
            reviewsButton
            PrimaryActionButton(
                title: "Add to cart",
                identifier: Identifiers.labDemoAddToCart,
                action: onAddToCart
            )
        }
        .padding(Spacing.large)
    }

    @ViewBuilder
    private var reviewsButton: some View {
        if let onReviews {
            Button(action: onReviews) {
                Text(isLoadingReviews ? "Loading…" : "Reviews")
                    .font(Typography.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .disabled(isLoadingReviews)
            .accessibilityIdentifier(Identifiers.labDemoReviews)
        }
    }
}

// A note in the Lab's demos: a bold line saying what happened, and a line saying why.
package struct LabNote: View {
    package let title: String
    package let detail: String

    package var body: some View {
        MessageBanner(tone: .info, title: title, detail: detail)
    }
}

// The demo cart the product pushes, in every style.
package struct LabCartView: View {
    package var body: some View {
        StatusView(
            symbolName: "cart.badge.plus",
            title: "Added to cart",
            message: "The same push, whichever style made it."
        )
        .accessibilityIdentifier(Identifiers.labDemoCart)
    }
}

// The demo reviews the product's view model pushes once they load.
package struct LabReviewsView: View {
    package var body: some View {
        StatusView(
            symbolName: "star.bubble",
            title: "4.8 out of 5",
            message: "The reviews arrived while you were still here, so the model pushed them."
        )
        .accessibilityIdentifier(Identifiers.labDemoReviewsScreen)
    }
}
