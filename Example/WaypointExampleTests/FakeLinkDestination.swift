//
//  FakeLinkDestination.swift
//  WaypointExampleTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleNavigation

@testable import WaypointExample

// Where a test sends its links: it keeps what opened, and the test decides when a guest signs in or
// cancels and when the screen over the app closes.
//
// Conformances:
// - `LinkDestination`, so the link inbox takes it in place of the main tabs.
final class FakeLinkDestination: LinkDestination {
    // `var` because the test closes the screen, and so does the inbox.
    private(set) var isCovered: Bool
    // `var` because each opened link adds its name.
    private(set) var opened: [String]
    // `var` because each request to sign in adds its reason.
    private(set) var reasons: [SignInReason]
    // `var` because the inbox hands it over when a link waits for a screen.
    private var onUncovered: (() -> Void)?
    // `var` because the inbox hands it over when a link waits for sign in.
    private var onSignedIn: (() -> Void)?
    // `var` because the inbox hands it over with `onSignedIn`.
    private var onCancelled: (() -> Void)?

    init(isCovered: Bool = false) {
        self.isCovered = isCovered
        opened = []
        reasons = []
        onUncovered = nil
        onSignedIn = nil
        onCancelled = nil
    }

    func uncover() {
        isCovered = false
    }

    func whenUncovered(_ action: @escaping () -> Void) {
        guard isCovered else {
            action()
            return
        }
        onUncovered = action
    }

    func signIn(
        for reason: SignInReason,
        then action: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        reasons.append(reason)
        onSignedIn = action
        onCancelled = onCancel
    }

    func open(_ target: LinkTarget) -> String {
        opened.append(name(of: target))
        return "opened"
    }

    func close() {
        isCovered = false
        onUncovered?()
    }

    func finishSignIn() {
        onSignedIn?()
    }

    func cancelSignIn() {
        onCancelled?()
    }

    private func name(of target: LinkTarget) -> String {
        switch target {
        case .product(let product):
            return "product \(product.id)"
        case .cart:
            return "cart"
        case .order(let order):
            return "order \(order.id)"
        case .checkout:
            return "checkout"
        }
    }
}
