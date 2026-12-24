//
//  Elevation.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI

// One shadow of the design system: a tint with its opacity in each appearance, a blur radius and
// how far it falls.
package nonisolated struct ShadowToken {
    package let lightOpacity: Double
    package let darkOpacity: Double
    package let radius: CGFloat
    package let offset: CGFloat

    package func opacity(in scheme: ColorScheme) -> Double {
        scheme == .dark ? darkOpacity : lightOpacity
    }
}

// The design system's shadows. Only what floats over a screen, such as a toast, is raised; cards
// use a hairline border instead. The scrim behind a sheet or an alert, and the glass of the bars,
// are the system's own, so they have no token.
package nonisolated enum Elevation {
    package static let raised = ShadowToken(
        lightOpacity: 0.14,
        darkOpacity: 0.45,
        radius: 14,
        offset: 8
    )
}

// Draws a shadow token under a view, darker in dark mode, where a soft shadow doesn't show.
//
// Conformances:
// - `ViewModifier`, so `raised()` can read the appearance from the environment.
package struct ElevationModifier: ViewModifier {
    private static let tint = Color(artHex: 0x0B0F2A)

    package let shadow: ShadowToken
    // `var` because a property wrapper needs one; it reads the appearance.
    @Environment(\.colorScheme) private var colorScheme

    package func body(content: Content) -> some View {
        content.shadow(
            color: Self.tint.opacity(shadow.opacity(in: colorScheme)),
            radius: shadow.radius,
            y: shadow.offset
        )
    }
}

extension View {
    package func raised() -> some View {
        modifier(ElevationModifier(shadow: Elevation.raised))
    }
}
