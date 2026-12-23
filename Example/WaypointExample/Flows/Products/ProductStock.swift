//
//  ProductStock.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// Whether a product can still be bought, whether the reader asked to hear when it is back, and what
// asking does.
package struct ProductStock {
    package let isInStock: Bool
    package let isAlertSet: Bool
    package let onSetAlert: () -> Void
}
