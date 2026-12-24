//
//  MainCoordinator+Links.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleAccount
import ExampleCart
import ExampleNavigation
import ExampleProducts
import ExampleStore
import Waypoint

// Opens links on the main tabs. Each opens in one transaction, which first closes whatever a router
// presented, so the reader sees one change and Back goes where it would have gone by hand.
//
// Conformances:
// - `LinkDestination`, so the link inbox sends the window's links here.
extension MainCoordinator: LinkDestination {
    // A presented view controller while no router presents anything: the share sheet, an alert, or
    // one of the Lab's demos, which run on routers of their own.
    var isCovered: Bool {
        router.presented == nil && sharedStack.presented == nil && CoveringScreen.current != nil
    }

    func uncover() {
        CoveringScreen.current?.dismiss(animated: true)
    }

    func whenUncovered(_ action: @escaping () -> Void) {
        Task { [weak self] in
            await CoveringScreen.waitUntil { self?.isCovered != true }
            action()
        }
    }

    func signIn(
        for reason: SignInReason,
        then action: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        router.dismissAll()
        gate.showSignIn(
            for: reason,
            then: action,
            onCancel: onCancel
        )
    }

    func open(_ target: LinkTarget) -> String {
        switch target {
        case .product(let product):
            return openProduct(product)
        case .cart:
            return openCart()
        case .order(let order):
            return openOrder(order)
        case .checkout:
            return openCheckout()
        }
    }

    private func openProduct(_ product: Product) -> String {
        router.transaction { tabs in
            tabs.dismissAll()
            tabs.select(MainTab.shop)
            tabs.router(for: MainTab.shop).setPath {
                ProductRoute(id: product.id, preview: product)
            }
        }
        return "tab shop, push Product \(product.id)"
    }

    private func openOrder(_ order: Order) -> String {
        showOrder(order)
        return "tab account, path Orders, Order \(order.id)"
    }

    // The cart over its first product, as Shop's Go to cart opens it, or the Cart tab when it is
    // empty.
    private func openCart() -> String {
        guard let first = cart.products.first else {
            return openCartTab()
        }
        router.transaction { tabs in
            tabs.dismissAll()
            self.openCart(over: first, in: tabs)
        }
        return "tab shop, path Product \(first.id), Cart"
    }

    private func openCartTab() -> String {
        router.transaction { tabs in
            tabs.dismissAll()
            tabs.select(MainTab.cart)
        }
        return "tab cart, which is empty,"
    }

    // Checkout over the cart, so closing it lands on the cart. An empty cart has nothing to check
    // out, so the Cart tab opens instead.
    private func openCheckout() -> String {
        guard let first = cart.products.first else {
            return openCartTab()
        }
        router.transaction { tabs in
            tabs.dismissAll()
            self.openCart(over: first, in: tabs)
            tabs.router(for: MainTab.shop).present(CheckoutRoute(), style: .fullScreenCover)
        }
        cart.startPresentedCheckout()
        return "tab shop, path Product \(first.id), Cart, present Checkout"
    }

    private func openCart(
        over product: Product,
        in tabs: NavigationTransaction
    ) {
        tabs.select(MainTab.shop)
        tabs.router(for: MainTab.shop).setPath {
            ProductRoute(id: product.id, preview: product)
            ShopCartRoute()
        }
    }
}
