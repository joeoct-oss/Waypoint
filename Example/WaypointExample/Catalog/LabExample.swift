//
//  LabExample.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// One demo in the Navigation Lab: the capability it shows, and where the shop uses the same thing.
// A demo that isn't built yet is listed as Soon and can't be run.
//
// Conformances:
// - `String` raw values, so the `-labExample backMenu` launch argument names a demo, and
//   accessibility identifiers use the same word.
// - `Codable` (from the raw values), so a demo can be saved with what opened it.
// - `CaseIterable`, so each capability lists its demos from this one declaration.
package nonisolated enum LabExample: String, CaseIterable, Codable {
    case goBack
    case pushFlow
    case backMenu
    case reselect
    case changeTabs
    case queuedCall
    case sheetStack
    case resizeSheet
    case popover
    case productLink
    case waitingLink
    case badLink
    case signInFirst
    case unsavedChanges
    case featureOff
    case comeBack
    case partlyRestored
    case signIn
    case signOut
    case expiredSession
    case confirm
    case inform
    case uiKitInSwiftUI
    case swiftUIInUIKit
    case existingScreen

    // The demos that run, with the kinds they are built in. The others are Soon. A demo that mixes
    // the two runs in both.
    private static let readyKinds: [LabExample: [FlowKind]] = [
        .goBack: [.swiftUI],
        .pushFlow: [.swiftUI],
        .backMenu: [.swiftUI],
        .reselect: [.swiftUI],
        .changeTabs: [.swiftUI],
        .queuedCall: [.swiftUI],
        .sheetStack: [.swiftUI],
        .resizeSheet: [.swiftUI],
        .signIn: [.swiftUI],
        .signOut: [.swiftUI],
        .expiredSession: [.swiftUI],
        .productLink: [.swiftUI],
        .waitingLink: [.swiftUI],
        .badLink: [.swiftUI],
        .signInFirst: [.swiftUI],
        .featureOff: [.swiftUI],
        .comeBack: [.swiftUI],
        .partlyRestored: [.swiftUI],
        .popover: [.swiftUI],
        .unsavedChanges: [.swiftUI],
        .confirm: [.swiftUI],
        .inform: [.swiftUI],
        .uiKitInSwiftUI: FlowKind.allCases,
        .swiftUIInUIKit: FlowKind.allCases,
        .existingScreen: FlowKind.allCases,
    ]

    // Whether the demo runs in the shop itself, which leaves the Lab, rather than full screen over
    // it. Links, guards and the saved place belong to the window, so only the shop can show them.
    package var runsInTheShop: Bool {
        switch self {
        case .productLink, .waitingLink, .badLink, .signInFirst, .featureOff, .comeBack, .partlyRestored:
            return true
        default:
            return false
        }
    }

    package var capability: LabCapability {
        switch self {
        case .goBack:
            return .stacks
        case .pushFlow:
            return .stacks
        case .backMenu:
            return .stacks
        case .reselect:
            return .tabs
        case .changeTabs:
            return .tabs
        case .queuedCall:
            return .tabs
        case .sheetStack:
            return .sheets
        case .resizeSheet:
            return .sheets
        case .popover:
            return .sheets
        case .productLink:
            return .links
        case .waitingLink:
            return .links
        case .badLink:
            return .links
        case .signInFirst:
            return .guards
        case .unsavedChanges:
            return .guards
        case .featureOff:
            return .guards
        case .comeBack:
            return .restoration
        case .partlyRestored:
            return .restoration
        case .signIn:
            return .rootSwitch
        case .signOut:
            return .rootSwitch
        case .expiredSession:
            return .rootSwitch
        case .confirm:
            return .alerts
        case .inform:
            return .alerts
        case .uiKitInSwiftUI:
            return .mixed
        case .swiftUIInUIKit:
            return .mixed
        case .existingScreen:
            return .mixed
        }
    }

    package var title: String {
        switch self {
        case .goBack:
            return "Go back to a screen that is gone"
        case .pushFlow:
            return "Push a flow that returns a result"
        case .backMenu:
            return "Jump back with the back button menu"
        case .reselect:
            return "Tap a tab again to go to its root"
        case .changeTabs:
            return "Add and remove tabs"
        case .queuedCall:
            return "Present while another change runs"
        case .sheetStack:
            return "Sheet over a sheet, close both"
        case .resizeSheet:
            return "Details sheet that resizes"
        case .popover:
            return "Popover that becomes a sheet"
        case .productLink:
            return "Open a product from a link"
        case .waitingLink:
            return "A link that waits for sign in"
        case .badLink:
            return "A link that leads nowhere"
        case .signInFirst:
            return "Sign in first"
        case .unsavedChanges:
            return "Keep unsaved changes"
        case .featureOff:
            return "A feature that is turned off"
        case .comeBack:
            return "Come back where you left"
        case .partlyRestored:
            return "Restore the part that still exists"
        case .signIn:
            return "Sign in, then show the tabs"
        case .signOut:
            return "Sign out, then show the login"
        case .expiredSession:
            return "Session ends with a sheet open"
        case .confirm:
            return "Confirm before something is lost"
        case .inform:
            return "Say that something happened"
        case .uiKitInSwiftUI:
            return "UIKit screen in a SwiftUI stack"
        case .swiftUIInUIKit:
            return "SwiftUI screen in a UIKit stack"
        case .existingScreen:
            return "Start a flow from an existing UIKit screen"
        }
    }

    // Where the shop does the same.
    package var shopEntry: String {
        switch self {
        case .goBack:
            return "Product, Back to cart"
        case .pushFlow:
            return "Product, Reviews"
        case .backMenu:
            return "Shop, a product, the cart"
        case .reselect:
            return "Turned off, so Shop keeps its place"
        case .changeTabs:
            return "Not in the shop, whose tabs never change"
        case .queuedCall:
            return "After sign in"
        case .sheetStack:
            return "Wish list, Sign in"
        case .resizeSheet:
            return "Shop, Filter"
        case .popover:
            return "Shop, Filter on iPad"
        case .productLink:
            return "Product, Share"
        case .waitingLink:
            return "An order link as a guest"
        case .badLink:
            return "A product that is gone"
        case .signInFirst:
            return "Orders as a guest"
        case .unsavedChanges:
            return "Addresses, Edit"
        case .featureOff:
            return "A link to a product's reviews"
        case .comeBack:
            return "Any product"
        case .partlyRestored:
            return "A product that is gone"
        case .signIn:
            return "Not in the shop, which guests can browse"
        case .signOut:
            return "Settings, Sign out"
        case .expiredSession:
            return "Any sheet"
        case .confirm:
            return "Cart, Remove"
        case .inform:
            return "A sold-out product"
        case .uiKitInSwiftUI:
            return "Product, Size guide"
        case .swiftUIInUIKit:
            return "Not in the shop, which is SwiftUI"
        case .existingScreen:
            return "Not in the shop, which has no older screens"
        }
    }

    package func isReady(in kind: FlowKind) -> Bool {
        Self.readyKinds[self, default: []].contains(kind)
    }
}
