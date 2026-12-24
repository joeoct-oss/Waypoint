//
//  MessageBanner.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI

// A message inside a screen, such as a wrong password or what a demo just did: an icon and a title
// in the tone's color, and an optional line under it. VoiceOver reads it as one element.
package struct MessageBanner: View {
    package let tone: MessageTone
    package let title: String
    package let detail: String?

    package var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.medium) {
            Image(systemName: tone.symbolName)
                .foregroundStyle(tone.tint.color)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.extraSmall) {
                Text(title)
                    .font(Typography.callout.weight(.semibold))
                    .foregroundStyle(tone.tint.color)
                if let detail {
                    Text(detail)
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.textSecondary.color)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, Spacing.large)
        .padding(.vertical, Spacing.medium)
        .background(tone.subtleTint.color, in: RoundedRectangle(cornerRadius: Radius.message))
        .accessibilityElement(children: .combine)
    }

    package init(
        tone: MessageTone,
        title: String,
        detail: String? = nil
    ) {
        self.tone = tone
        self.title = title
        self.detail = detail
    }
}
