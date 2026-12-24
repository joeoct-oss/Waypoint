//
//  RouteTrail.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI

// The thin strip under the navigation bar that shows the current path: a dot for each screen below,
// and the Nova arrow for the screen you are on. A trail wider than the screen scrolls sideways, and
// starts at the end, where the reader is.
package struct RouteTrail: View {
    package let steps: [String]

    package var body: some View {
        ViewThatFits(in: .horizontal) {
            path
                .frame(maxWidth: .infinity, alignment: .leading)
            ScrollView(.horizontal, showsIndicators: false) { path }
                .defaultScrollAnchor(.trailing)
        }
        .frame(minHeight: Size.trailHeight)
        .background(Palette.brandSubtle.color, in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var path: some View {
        HStack(spacing: Spacing.small) {
            ForEach(steps.indices, id: \.self) { index in
                step(at: index)
            }
        }
        .padding(.horizontal, Spacing.medium)
        .font(Typography.code)
        .lineLimit(1)
    }

    private var accessibilityText: String {
        "Route trail: " + steps.joined(separator: ", ")
    }

    private var connector: some View {
        Rectangle()
            .fill(Palette.brand.color.opacity(0.55))
            .frame(width: 14, height: 2)
    }

    package init(
        steps: [String]
    ) {
        self.steps = steps
    }

    @ViewBuilder
    private func step(at index: Int) -> some View {
        if index > 0 {
            connector
        }
        if index == steps.count - 1 {
            currentStep(steps[index])
        } else {
            earlierStep(steps[index])
        }
    }

    private func earlierStep(_ name: String) -> some View {
        HStack(spacing: Spacing.extraSmall) {
            Circle()
                .fill(Palette.textSecondary.color)
                .frame(width: 6, height: 6)
            Text(name)
        }
        .foregroundStyle(Palette.textSecondary.color)
    }

    private func currentStep(_ name: String) -> some View {
        HStack(spacing: Spacing.extraSmall) {
            Image(systemName: "location.north.fill")
                .imageScale(.small)
                .rotationEffect(.degrees(90))
                .flipsForRightToLeftLayoutDirection(true)
            Text(name)
                .fontWeight(.semibold)
        }
        .foregroundStyle(Palette.accent.color)
    }
}
