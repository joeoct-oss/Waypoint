//
//  OrderPlacedView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleStore
import SwiftUI

// Order placed (MA-09), shown in place of checkout once the order goes through: the order's number
// and when it arrives, where the receipt went, and the total, with Continue shopping and View
// order. The screen reports both, and the cart coordinator closes checkout.
package struct OrderPlacedView: View {
    package let order: Order
    // `nil` leaves the receipt out.
    package let email: String?
    package let onContinueShopping: () -> Void
    package let onViewOrder: () -> Void

    private var message: String {
        let arrival = "Order \(order.id) arrives in 2 days."
        guard let email else {
            return arrival
        }
        return arrival + " We sent the receipt to \(email)."
    }

    package var body: some View {
        StatusView(
            symbolName: "checkmark.seal",
            title: "Order placed",
            message: message
        )
        .accessibilityIdentifier(Identifiers.orderPlaced)
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden()
        .bottomActionBar { actions }
    }

    private var actions: some View {
        VStack(spacing: Spacing.medium) {
            total
            PrimaryActionButton(
                title: "Continue shopping",
                identifier: Identifiers.continueShopping,
                action: onContinueShopping
            )
            SecondaryActionButton(
                title: "View order",
                identifier: Identifiers.viewOrder,
                action: onViewOrder
            )
        }
        .padding(Spacing.large)
    }

    private var total: some View {
        LabeledContent("Total paid") {
            PriceText(order.total, showsCents: true)
        }
        .font(Typography.headline)
        .foregroundStyle(Palette.text.color)
        .padding(.vertical, Spacing.medium)
        .rowsCard()
    }
}
