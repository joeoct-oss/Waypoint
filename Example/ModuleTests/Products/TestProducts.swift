//
//  TestProducts.swift
//  ExampleProductsTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleNavigation
import ExampleProducts
import ExampleServices
import ExampleStore
import SwiftUI
import Understudy
import Waypoint

// A catalog for tests, written by Understudy: `products` is what the test gives, and
// `productSpy` answers only the ids the test scripts, `nil` for the rest.
//
// Conformances:
// - `ProductCatalog`, so a feature lists it in place of the sample catalog.
@GenerateSpies
final class ProductCatalogSpy: ProductCatalog {
    // `var` because Understudy records each read of a spied property; the tests never set it.
    @SpiedProperty var products: [Product]

    @Spied func product(id: Int) -> Product?
}

extension ProductCatalogSpy {
    // A catalog of exactly these products, each found by its id, so a test knows what the
    // screens can list.
    convenience init(holding products: [Product]) {
        self.init(products: products)
        for product in products {
            productSpy.willReturn(product, for: product.id)
        }
    }
}

// A products factory for a test, on its store, with its gate and catalog, and plain links.
enum TestProducts {
    static func makeFactory(
        store: LocalStore,
        gate: any SheetAccountGating,
        catalog: any ProductCatalog = SampleCatalog()
    ) -> ProductsFactory {
        let navigation = ProductsNavigation(
            configuration: NavigationConfiguration(),
            usesSystemLinks: false,
            linksToMissingDestination: false
        )
        let dependencies = ProductsDependencies(
            catalog: catalog,
            store: store,
            gate: gate,
            navigation: navigation,
            cartScreen: { _ in AnyView(EmptyView()) }
        )
        return ProductsFactory(dependencies: dependencies)
    }
}
