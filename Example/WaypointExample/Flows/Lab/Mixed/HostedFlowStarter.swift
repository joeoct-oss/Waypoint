//
//  HostedFlowStarter.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI
import UIKit
import Waypoint

// Starts a Waypoint flow from a UIKit screen that knows nothing of Waypoint (MX-03), and gives the
// screen the flow's result. It makes the router and the container the flow needs, so the screen
// wires neither.
//
// Stand-in for Waypoint: starting a flow from a view controller. To port, delete this and call the
// coordinator's own start.
final class HostedFlowStarter {
    private static let flowID = FlowID("labHost")

    private let router: StackRouter

    init(navigation: NavigationConfiguration) {
        router = StackRouter(flow: Self.flowID, configuration: navigation)
    }

    // Presents the checkout over `host`, and dismisses it before `onFinish` gets the result. A
    // second start while it is up does nothing.
    func startCheckout(
        from host: UIViewController,
        onFinish: @escaping (FlowResult<Int>) -> Void
    ) {
        let checkout = HostedCheckoutCoordinator()
        let outcome = router.present(checkout, style: .fullScreenCover) { [weak host] result in
            host?.dismiss(animated: true)
            onFinish(result)
        }
        guard outcome.didChange else {
            return
        }
        let container = UIHostingController(rootView: checkout.view)
        container.modalPresentationStyle = .fullScreen
        host.present(container, animated: true)
    }
}
