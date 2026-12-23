//
//  CoveringScreen.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import UIKit

// The screen presented over the app's window, found through UIKit, since a router knows only the
// screens it presented itself.
//
// Stand-in for Waypoint: noticing a screen Waypoint didn't present. To port, delete this and let
// the routers wait for it.
enum CoveringScreen {
    // How often a waiting link looks whether the screen has gone: nothing tells the app when a
    // system sheet closes.
    private static let checkInterval = Duration.milliseconds(250)

    static var current: UIViewController? {
        UIApplication.shared.connectedScenes
            .compactMap { scene in scene as? UIWindowScene }
            .filter { scene in scene.activationState == .foregroundActive }
            .compactMap { scene in scene.keyWindow?.rootViewController?.presentedViewController }
            .first
    }

    static func waitUntil(_ isGone: () -> Bool) async {
        while !isGone() {
            try? await Task.sleep(for: checkInterval)
        }
    }
}
