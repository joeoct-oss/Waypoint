//
//  PriceText.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI

// A price in the shop's currency: whole dollars in a list or on a product, and with cents in a
// total.
package struct PriceText: View {
    private static let currencyCode = "USD"

    package let amount: Decimal
    package let showsCents: Bool

    private var format: Decimal.FormatStyle.Currency {
        let currency = Decimal.FormatStyle.Currency(code: Self.currencyCode)
        return showsCents ? currency : currency.precision(.fractionLength(0))
    }

    package var body: some View {
        Text(amount, format: format)
    }

    package init(
        _ amount: Decimal,
        showsCents: Bool = false
    ) {
        self.amount = amount
        self.showsCents = showsCents
    }
}
