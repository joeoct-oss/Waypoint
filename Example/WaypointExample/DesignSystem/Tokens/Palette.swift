//
//  Palette.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// The color tokens from the example app's design system, built on the Waypoint identity's
// Constellation palette. Text pairs pass 4.5:1 on their backgrounds in both appearances.
//
// Two roles carry meaning: `accent` (Nova) marks where you are, such as the current route and the
// SwiftUI kind, and `brand` (Star line) marks what you can do, such as actions, links and the UIKit
// kind. A call recovered by a fallback is `warning`, never `error`, because the call worked.
package nonisolated enum Palette {
    package static let background = ColorToken(light: 0xF7F8FF, dark: 0x0B0F2A)
    package static let surface = ColorToken(light: 0xFFFFFF, dark: 0x151A3D)
    package static let surfaceSecondary = ColorToken(light: 0xEEF0FB, dark: 0x1E2450)
    package static let text = ColorToken(light: 0x0B0F2A, dark: 0xEEF0FF)
    package static let textSecondary = ColorToken(light: 0x3E4566, dark: 0xC3C8E8)
    package static let textTertiary = ColorToken(light: 0x5F6588, dark: 0x9BA2CC)
    package static let line = ColorToken(light: 0xE1E4F5, dark: 0x2A3166)
    package static let brand = ColorToken(light: 0x4F5FE0, dark: 0x8B98FF)
    package static let brandSubtle = ColorToken(light: 0xECEEFF, dark: 0x232A5E)
    package static let accent = ColorToken(light: 0xD62F86, dark: 0xFF5BAA)
    package static let accentSubtle = ColorToken(light: 0xFDEAF3, dark: 0x3A1A3E)
    package static let success = ColorToken(light: 0x0B7A55, dark: 0x4FD1A1)
    package static let successSubtle = ColorToken(light: 0xE5F6EF, dark: 0x12332F)
    package static let warning = ColorToken(light: 0x8F5200, dark: 0xF2B451)
    package static let warningSubtle = ColorToken(light: 0xFFF3DF, dark: 0x3A2E14)
    package static let error = ColorToken(light: 0xB8203A, dark: 0xFF7A8C)
    package static let errorSubtle = ColorToken(light: 0xFDECEE, dark: 0x3E1A26)
    package static let onBrand = ColorToken(light: 0xFFFFFF, dark: 0x0B0F2A)
    // Toasts are dark in both appearances: green for a call that worked, amber for a recovered one
    // and red for one that strict mode counts as a failure.
    package static let toast = ColorToken(light: 0x151A3D, dark: 0x232A5E)
    package static let onToast = ColorToken(light: 0xEEF0FF, dark: 0xEEF0FF)
    package static let toastAmber = ColorToken(light: 0xF2B451, dark: 0xF2B451)
    package static let toastSuccess = ColorToken(light: 0x4FD1A1, dark: 0x4FD1A1)
    package static let toastError = ColorToken(light: 0xFF7A8C, dark: 0xFF7A8C)
    package static let toastDetail = ColorToken(light: 0xB4BADB, dark: 0xB4BADB)
}
