//
//  LinkDelivery.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleNavigation
import Foundation

// One link on its way: what it opens, the link as it came, and how it got here, which its report
// says.
struct LinkDelivery {
    let link: AppLink
    let url: URL
    let arrival: LinkArrival
    // Whether the reader typed it in the link tester, which shows a refused one itself.
    let isTyped: Bool

    func arriving(_ arrival: LinkArrival) -> LinkDelivery {
        LinkDelivery(
            link: link,
            url: url,
            arrival: arrival,
            isTyped: isTyped
        )
    }

    // What to say once it opened and changed the app as `change` says.
    func report(change: String) -> LinkReport {
        LinkReport(
            isRefused: false,
            title: arrival.title,
            detail: detail(change: change)
        )
    }

    private func detail(change: String) -> String {
        switch arrival {
        case .link:
            return "\(url) · \(change) in one change."
        case .notification:
            return "The payload decoded to \(link.name) and went through the link inbox."
        case .signIn:
            return "The waiting link \(url) resumed once sign in finished."
        case .closedScreen:
            return "The link waited until the screen over the app was gone, then ran."
        }
    }
}

// How a link got to open: straight from a link or a notification, or after it waited.
enum LinkArrival {
    case link
    case notification
    case signIn
    case closedScreen

    var title: String {
        switch self {
        case .link:
            return "Opened from a link"
        case .notification:
            return "Opened from a notification"
        case .signIn:
            return "Opened after sign in"
        case .closedScreen:
            return "Opened once the screen closed"
        }
    }
}
