//
//  NavigationTreeView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI
import UIKit

// The Lab's navigation tree (DB-01): the tab router, each stack with its screens, and any flow
// presented over them, drawn with a dashed border. An arrow marks the screen the reader is on.
// Under it is the same tree as the routers print it with `debugTree()`, which Copy puts on the
// pasteboard for a bug report. Route values stay private.
package struct NavigationTreeView: View {
    package let tree: String

    private var rows: [NavigationTreeRow] {
        NavigationTreeRow.rows(in: tree)
    }

    package var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.medium) {
                ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                    NavigationTreeNode(row: row)
                }
                printedTree
            }
            .padding(Spacing.large)
        }
        .background(Palette.background.color)
        .toolbar { copyItem }
    }

    // A deep tree is wider than the screen, so the text scrolls sideways.
    private var printedTree: some View {
        ScrollView(.horizontal) {
            Text(tree)
                .font(Typography.code)
                .foregroundStyle(Palette.textSecondary.color)
                .textSelection(.enabled)
                .accessibilityIdentifier(Identifiers.navigationTree)
        }
    }

    private var copyItem: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button("Copy as text", systemImage: "doc.on.doc", action: copyTree)
                .accessibilityIdentifier(Identifiers.copyTree)
        }
    }

    package init(
        tree: String
    ) {
        self.tree = tree
    }

    private func copyTree() {
        UIPasteboard.general.string = tree
    }
}

// One router in the drawn tree: its name, then its screens, with an arrow on the one that shows.
private struct NavigationTreeNode: View {
    private static let dash: [CGFloat] = [
        5,
        4,
    ]

    let row: NavigationTreeRow

    private var borderStyle: StrokeStyle {
        StrokeStyle(lineWidth: 1, dash: row.isPresented ? Self.dash : [])
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.extraSmall) {
            Text(row.name)
                .font(Typography.label)
                .foregroundStyle(Palette.textTertiary.color)
            ForEach(Array(row.steps.enumerated()), id: \.offset) { index, step in
                makeStep(step, isCurrent: row.isCurrent && index == row.steps.count - 1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.medium)
        .background(Palette.surface.color, in: RoundedRectangle(cornerRadius: Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.card)
                .strokeBorder(Palette.line.color, style: borderStyle)
        }
        .padding(.leading, Spacing.large * CGFloat(row.depth))
    }

    @ViewBuilder
    private func makeStep(_ step: String, isCurrent: Bool) -> some View {
        if isCurrent {
            Label(step, systemImage: "arrow.forward")
                .font(Typography.code.weight(.bold))
                .foregroundStyle(Palette.brand.color)
                .accessibilityIdentifier(Identifiers.currentTreeStep)
        } else {
            Text(step)
                .font(Typography.code)
                .foregroundStyle(Palette.text.color)
        }
    }
}
