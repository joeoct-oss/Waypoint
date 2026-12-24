//
//  ProductCatalog.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// The products the shop sells. The app's catalog is `SampleCatalog`, the fixed sample products; a
// test passes a catalog of its own, so a screen can be tried with other products.
package protocol ProductCatalog {
    // Every product, in the order the shop lists them.
    var products: [Product] { get }

    // The product with this id, or `nil` when the catalog has none.
    func product(id: Int) -> Product?

    // Whether the product can still be bought.
    func isInStock(id: Int) -> Bool

    // Loads the products again, after one didn't load.
    func reload()
}

extension ProductCatalog {
    // The products with these ids, in the same order, leaving out ids the catalog has none for.
    package func products(withIDs ids: [Int]) -> [Product] {
        ids.compactMap { product(id: $0) }
    }

    // Everything is in stock unless a catalog says otherwise.
    package func isInStock(id: Int) -> Bool {
        true
    }

    // A catalog that never fails has nothing to load again.
    package func reload() { }
}

// The fixed sample products, `Product.all`. The Pole Star Lamp sells out while the reader looks at
// it, so its page can show what happens then.
//
// Conformances:
// - `ProductCatalog`, so the app hands it to every feature that lists products.
package struct SampleCatalog: ProductCatalog {
    private static let soldOutID = 6

    package init() { }

    package var products: [Product] {
        Product.all
    }

    package func product(id: Int) -> Product? {
        Product.find(id: id)
    }

    package func isInStock(id: Int) -> Bool {
        id != Self.soldOutID
    }
}

// The sample products behind a connection that is down until the reader tries again. The
// `productFails` launch argument asks for it, so a UI test can see a product that didn't load.
//
// Conformances:
// - `ProductCatalog`, so the app hands it to the features in place of the sample catalog.
package final class UnsteadyCatalog: ProductCatalog {
    private let samples: SampleCatalog
    // `var` because `reload()` brings the connection back.
    private var isDown: Bool

    package var products: [Product] {
        samples.products
    }

    package init() {
        samples = SampleCatalog()
        isDown = true
    }

    package func product(id: Int) -> Product? {
        isDown ? nil : samples.product(id: id)
    }

    package func isInStock(id: Int) -> Bool {
        samples.isInStock(id: id)
    }

    package func reload() {
        isDown = false
    }
}
