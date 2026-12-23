//
//  LinkPatternTests.swift
//  WaypointExampleTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleNavigation
import Foundation
import Testing

// The links the app opens: what each pattern matches, what it refuses, and that a shared link leads
// back to its product.
struct LinkPatternTests {
    private nonisolated static let opened: [LinkSample: AppLink] = [
        .product: .product(1),
        .cart: .cart,
        .order: .order(1042),
        .checkout: .checkout,
        .missingProduct: .product(999),
        .reviews: .reviews(1),
    ]

    @Test("A link opens the place its pattern names", arguments: Self.opened)
    func linkOpensItsPlace(sample: LinkSample, expected: AppLink) throws {
        let url = try #require(URL(string: sample.link))

        #expect(LinkPattern.match(url) == .link(expected))
    }

    @Test("A link no pattern fits opens nothing")
    func unknownLinkOpensNothing() throws {
        let url = try #require(URL(string: LinkSample.unknown.link))

        #expect(LinkPattern.match(url) == .noPattern)
    }

    @Test("A link whose number isn't one says so")
    func badNumberSaysSo() throws {
        let url = try #require(URL(string: LinkSample.badNumber.link))

        #expect(LinkPattern.match(url) == .badNumber)
    }

    @Test("A shared product link opens the same product")
    func sharedLinkOpensTheSameProduct() throws {
        let url = try #require(LinkPattern.sharedProduct.url(id: 3))

        #expect(url.absoluteString == "https://example.com/product/3")
        #expect(LinkPattern.match(url) == .link(.product(3)))
    }

    @Test("The website's file lists every web pattern and no app one")
    func websiteFileListsWebPatterns() {
        #expect(AppLinksFile.json.contains("/product/*"))
        #expect(AppLinksFile.json.contains("/cart"))
        #expect(!AppLinksFile.json.contains("myshop"))
    }

    @Test("A notification that can't be read has no payload")
    func brokenNotificationHasNoPayload() {
        #expect(OrderPayload.decode(#"{"orderID": 1042}"#)?.orderID == 1042)
        #expect(OrderPayload.decode(#"{"order": "soon"}"#) == nil)
    }
}
