//
//  SheetOptionsModifier.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI
import Waypoint

// Draws a sheet the way its Waypoint `SheetOptions` say: the sizes it rests at and opens at, the
// drag indicator, and whether a swipe can close it. The app's sheets are still SwiftUI's own, bound
// to the routers, so this is the one place that turns the router's options into SwiftUI modifiers;
// no screen sets a detent of its own. It goes away when Waypoint draws sheets.
//
// `.fitsContent` and app-defined sizes need that renderer, so until then they show as large.
//
// Stand-in for Waypoint: drawn presentations. To port, delete this once Waypoint applies
// `SheetOptions` itself.
//
// Conformances:
// - `ViewModifier`, so a coordinator gives its sheet's content `.sheetOptions(_:)`.
package struct SheetOptionsModifier: ViewModifier {
    package let options: SheetOptions
    // Runs with the size the reader dragged the sheet to.
    package let onResize: (SheetDetent) -> Void
    // `var` because the reader drags the sheet between its sizes.
    @State private var selection: PresentationDetent

    private var detents: Set<PresentationDetent> {
        Set(options.detents.map(Self.presentationDetent(for:)))
    }

    private var dragIndicator: Visibility {
        switch options.showsDragIndicator {
        case .some(true):
            return .visible
        case .some(false):
            return .hidden
        case .none:
            return .automatic
        }
    }

    package init(
        options: SheetOptions,
        onResize: @escaping (SheetDetent) -> Void
    ) {
        self.options = options
        self.onResize = onResize
        let opening = options.selectedDetent ?? options.detents.first ?? .large
        _selection = State(initialValue: Self.presentationDetent(for: opening))
    }

    private static func presentationDetent(for detent: SheetDetent) -> PresentationDetent {
        switch detent {
        case .medium:
            return .medium
        case .large, .fitsContent, .custom:
            return .large
        case .fraction(let fraction):
            return .fraction(fraction)
        case .height(let height):
            return .height(height)
        }
    }

    package func body(content: Content) -> some View {
        content
            .presentationDetents(detents, selection: $selection)
            .presentationDragIndicator(dragIndicator)
            .interactiveDismissDisabled(!options.allowsInteractiveDismiss)
            .onChange(of: selection) { reportSize() }
    }

    private func reportSize() {
        let detent = options.detents.first { option in
            Self.presentationDetent(for: option) == selection
        }
        if let detent {
            onResize(detent)
        }
    }
}

extension View {
    // Sizes and locks the sheet this view is the content of. A new set of options, such as the
    // saved sheet swapping to the wish list, starts at its own opening size. `onResize` runs when
    // the reader drags the sheet to another size.
    package func sheetOptions(
        _ options: SheetOptions?,
        onResize: @escaping (SheetDetent) -> Void = { _ in }
    ) -> some View {
        modifier(SheetOptionsModifier(options: options ?? .default, onResize: onResize))
            .id(options)
    }
}
