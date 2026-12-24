//
//  FactChip.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI

// One short fact about a thing, such as "In stock", in a capsule of its tone's subtle color.
package struct FactChip: View {
    package let text: String
    package let tone: MessageTone

    package var body: some View {
        Text(text)
            .font(Typography.label)
            .foregroundStyle(tone.tint.color)
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, Spacing.extraSmall)
            .background(tone.subtleTint.color, in: Capsule())
    }

    package init(
        text: String,
        tone: MessageTone
    ) {
        self.text = text
        self.tone = tone
    }
}
