//
//  DetailPushRoute.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import WaypointCore

// The Lab's Detail push flow: the shop list at the root, a product pushed above it, and the cart
// pushed above the product.
//
// Conformances:
// - `NavigationFlow`, so the flow's routes name it and its stack is declared for it.
package enum DetailPushFlow: NavigationFlow { }

// The screen the Detail push flow opens on: its shop list, a product above it, or the cart above
// that product.
package enum DetailPushStart {
    case list
    case product
    case cart
}

// A product in the Detail push flow, pushed from the shop list.
//
// Conformances:
// - `Route`, so the flow's stack router can push it and find its destination.
package struct DetailProductRoute: Route {
    package typealias Flow = DetailPushFlow

    package let productID: Int

    package init(
        productID: Int
    ) {
        self.productID = productID
    }
}

// The cart in the Detail push flow, pushed by the product's Add to cart.
//
// Conformances:
// - `Route`, so the flow's stack router can push it, pop to it and find its destination.
package struct DetailCartRoute: Route {
    package typealias Flow = DetailPushFlow

    package let productID: Int
}

// The review's note in the Write a review flow, pushed by the rating screen with the stars picked.
// It names no flow, so the review flow's own stack router pushes it.
//
// Conformances:
// - `Route`, so the review flow's router can push it and find its destination.
package struct DetailReviewNoteRoute: Route {
    package let rating: Int

    package init(
        rating: Int
    ) {
        self.rating = rating
    }
}
