//
//  LabOwnDemo.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// A demo whose screen makes and keeps its own coordinator, so the Lab holds nothing for it: a
// popover, the alerts and dialogs, and the three that mix UIKit and SwiftUI.
//
// Conformances:
// - `Hashable`, so `LabDemo` stays comparable.
package enum LabOwnDemo: Hashable {
    case popover
    case dialog(LabDialog)
    case sizeGuide
    case uiKitStack
    case existingScreen
}
