//
//  DemoCloseItem.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import SwiftUI

// The Close button of a demo that keeps its own coordinator.
//
// Conformances:
// - `ToolbarContent`, so a demo's root puts it in its bar.
struct DemoCloseItem: ToolbarContent {
    let onClose: () -> Void

    var body: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Close", systemImage: "xmark", action: onClose)
                .accessibilityIdentifier(Identifiers.labDemoClose)
        }
    }
}
