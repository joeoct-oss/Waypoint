//
//  OrderPayload.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import Foundation

// What a notification about an order carries, such as "Your order is on its way": the order's
// number. A payload that can't be read is `nil`, so a bad one is reported instead of crashing.
//
// Conformances:
// - `Decodable`, so it reads the notification's JSON.
package nonisolated struct OrderPayload: Decodable {
    package let orderID: Int

    package static func decode(_ json: String) -> OrderPayload? {
        try? JSONDecoder().decode(OrderPayload.self, from: Data(json.utf8))
    }
}
