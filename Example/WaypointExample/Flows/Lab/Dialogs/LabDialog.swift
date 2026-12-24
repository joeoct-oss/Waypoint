//
//  LabDialog.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// The Lab's three ways to interrupt the reader, each with its question and answers.
//
// Conformances:
// - `Hashable`, so a demo can name one.
package enum LabDialog: Hashable {
    case confirm
    case inform
    case unsavedChanges

    var title: String {
        switch self {
        case .confirm:
            return "Confirm"
        case .inform:
            return "Inform"
        case .unsavedChanges:
            return "Unsaved changes"
        }
    }

    var summary: String {
        switch self {
        case .confirm:
            return "An alert, because taking the product away loses it."
        case .inform:
            return "An alert with one thing to do about it."
        case .unsavedChanges:
            return "Going back asks first, because the note would be lost."
        }
    }

    // The button that makes the demo ask.
    var trigger: String {
        switch self {
        case .confirm:
            return "Remove the lamp"
        case .inform:
            return "Buy a sold-out product"
        case .unsavedChanges:
            return "Leave the note"
        }
    }

    var question: String {
        switch self {
        case .confirm:
            return "Remove Orbit Lamp from your cart?"
        case .inform:
            return "Pole Star Lamp is sold out"
        case .unsavedChanges:
            return "Discard your note?"
        }
    }

    // The answer that does something.
    var action: String {
        switch self {
        case .confirm:
            return "Remove"
        case .inform:
            return "Notify me"
        case .unsavedChanges:
            return "Discard"
        }
    }

    // The answer that changes nothing.
    var refusal: String {
        switch self {
        case .confirm:
            return "Cancel"
        case .inform:
            return "OK"
        case .unsavedChanges:
            return "Keep editing"
        }
    }

    // Whether the action loses something, which the system draws in red.
    var isDestructive: Bool {
        self != .inform
    }
}
