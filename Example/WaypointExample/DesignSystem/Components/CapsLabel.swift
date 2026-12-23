//
//  CapsLabel.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI

extension View {
    // The small uppercase label over a section or a field. The text itself stays in sentence case,
    // so VoiceOver reads words, not letters.
    package func capsLabel() -> some View {
        font(Typography.label)
            .textCase(.uppercase)
            .foregroundStyle(Palette.textTertiary.color)
    }
}
