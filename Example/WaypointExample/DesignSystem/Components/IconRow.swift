//
//  IconRow.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI

// A row that starts with an icon tile: a title, a line under it, and what the row ends with, such
// as a count or a chip. The screen puts it in a button when a tap opens something.
//
// Conformances:
// - `Trailing: View`: what the row ends with.
package struct IconRow<Trailing: View>: View {
    package let symbolName: String
    package let tint: ColorToken
    package let fill: ColorToken
    package let title: String
    package let detail: String
    private let trailing: Trailing

    package var body: some View {
        HStack(spacing: Spacing.medium) {
            IconTile(
                symbolName: symbolName,
                size: Size.rowIcon,
                tint: tint,
                fill: fill
            )
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Typography.headline)
                    .foregroundStyle(Palette.text.color)
                Text(detail)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.textTertiary.color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .contentShape(Rectangle())
    }

    package init(
        symbolName: String,
        tint: ColorToken,
        fill: ColorToken,
        title: String,
        detail: String,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.symbolName = symbolName
        self.tint = tint
        self.fill = fill
        self.title = title
        self.detail = detail
        self.trailing = trailing()
    }
}

extension IconRow where Trailing == EmptyView {
    package init(
        symbolName: String,
        tint: ColorToken,
        fill: ColorToken,
        title: String,
        detail: String
    ) {
        self.init(
            symbolName: symbolName,
            tint: tint,
            fill: fill,
            title: title,
            detail: detail,
            trailing: { EmptyView() }
        )
    }
}
