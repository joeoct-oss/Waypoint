//
//  ProductLoadView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI

// A product's page once it loads (MA-10). When it doesn't, the screen says so and Try again loads
// it in place: the screen stays on the stack, so Back still works and the path never changes.
//
// Conformances:
// - `Detail: View`: the product's page.
package struct ProductLoadView<Detail: View>: View {
    package let makeDetail: () -> Detail?
    package let onRetry: () -> Void

    // `var` because each Try again counts one more attempt, which loads the page again.
    @State private var attempt = 1

    package var body: some View {
        content
            .id(attempt)
    }

    @ViewBuilder
    private var content: some View {
        if let detail = makeDetail() {
            detail
        } else {
            failure
        }
    }

    private var failure: some View {
        let retry = StatusAction(
            title: "Try again",
            identifier: Identifiers.productRetry,
            onSelect: loadAgain
        )
        return StatusView(
            symbolName: "wifi.exclamationmark",
            title: "This product did not load",
            message: "Check your connection and try again.",
            action: retry
        )
        .background(Palette.background.color)
    }

    package init(
        makeDetail: @escaping () -> Detail?,
        onRetry: @escaping () -> Void
    ) {
        self.makeDetail = makeDetail
        self.onRetry = onRetry
    }

    private func loadAgain() {
        onRetry()
        attempt += 1
    }
}
