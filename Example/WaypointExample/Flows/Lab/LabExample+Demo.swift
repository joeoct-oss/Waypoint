//
//  LabExample+Demo.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog

// Kept out of `Catalog`, which the UI tests compile too, because `LabDemo` is the app's alone.
extension LabExample {
    // What runs the demo, or `nil` for one that is Soon.
    package var demo: LabDemo? {
        switch self {
        case .goBack:
            return .detailPush
        case .pushFlow:
            return .detailPushOnProduct
        case .backMenu:
            return .detailPushOnCart
        case .reselect, .changeTabs:
            return .tabs
        case .sheetStack:
            return .sheet
        case .resizeSheet:
            return .detailsSheet
        case .queuedCall:
            return .rootSwitch(.queuedCall)
        case .signIn:
            return .rootSwitch(.signIn)
        case .signOut:
            return .rootSwitch(.signOut)
        case .expiredSession:
            return .rootSwitch(.expiredSession)
        case .popover:
            return .own(.popover)
        case .unsavedChanges:
            return .own(.dialog(.unsavedChanges))
        case .confirm:
            return .own(.dialog(.confirm))
        case .inform:
            return .own(.dialog(.inform))
        case .uiKitInSwiftUI:
            return .own(.sizeGuide)
        case .swiftUIInUIKit:
            return .own(.uiKitStack)
        case .existingScreen:
            return .own(.existingScreen)
        default:
            return nil
        }
    }
}
