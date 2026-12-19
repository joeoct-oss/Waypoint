//
//  WishlistCoordinatorTests.swift
//  ExampleProductsTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleNavigation
import ExampleProducts
import ExampleStore
import ExampleTestSupport
import Testing
import Understudy
import Waypoint

// The wish list, the child flow Shop presents: a suggestion's Save asks a guest to
// sign in over the wish list and saves nothing yet, a signed-in reader's Save adds the product to
// the wish list the store keeps, and Done closes the flow, leaving nothing presented.
struct WishlistCoordinatorTests {
    private static let lampID = 1

    @Test("A guest's save asks to sign in over the wishlist")
    func guestSaveSignsInOverTheWishlist() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let gate = FakeAccountGate(isSignedIn: false)
        let wishlist = TestProducts.makeFactory(store: store, gate: gate).makeWishlistFlow(onCloseAll: { })
        let lamp = try #require(Product.find(id: Self.lampID))

        wishlist.save(lamp)

        let expected: [SignInReason] = [
            .save
        ]
        #expect(gate.reasons == expected)
        #expect(wishlist.productIDs.isEmpty)
        #expect(store.wishlistProductIDs.isEmpty)
    }

    @Test("A signed-in save adds to the wishlist")
    func signedInSaveAddsToTheWishlist() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let gate = FakeAccountGate(isSignedIn: true)
        let wishlist = TestProducts.makeFactory(store: store, gate: gate).makeWishlistFlow(onCloseAll: { })
        let lamp = try #require(Product.find(id: Self.lampID))

        wishlist.save(lamp)

        let expected = [
            Self.lampID
        ]
        #expect(wishlist.productIDs == expected)
        #expect(store.wishlistProductIDs == expected)
    }

    @Test("Done closes the wishlist")
    func doneClosesTheWishlist() {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let gate = FakeAccountGate(isSignedIn: false)
        let wishlist = TestProducts.makeFactory(store: store, gate: gate).makeWishlistFlow(onCloseAll: { })
        let shop = StackRouter()
        let results = Spy<FlowResult<Void>, Void>()
        shop.present(wishlist) { result in
            results(result)
        }

        let presentedBeforeDone = shop.presented === wishlist.router
        wishlist.done()

        #expect(presentedBeforeDone)
        #expect(shop.presented == nil)
        #expect(results.callCount == 1)
    }
}
