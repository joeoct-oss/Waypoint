//
//  RootSwitchCoordinator.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import ExampleNavigation
import Observation
import SwiftUI
import Waypoint

// The root switch demo (LG-01 to LG-04, TX-03): a login that turns into tabs and back. Signing in
// makes a new tab coordinator, so nothing of the last reader's is left, and Back can't reach the
// login. Signing out, and a session that ends while a sheet is open, close everything over the tabs
// and show the login in one change. The queued call presents What's new from inside the change that
// selects Shop, so Waypoint answers `.queued` and presents it right after.
//
// Stand-in for Waypoint: app root. To port, delete `root` and `tabs` and ask Waypoint's root router
// to switch between the two flows.
//
// Conformances:
// - `Observable` (from `@Observable`), so the demo redraws when the root, the login's state or a
//   sheet changes.
@Observable
package final class RootSwitchCoordinator {
    private static let signInDelay = Duration.milliseconds(600)
    private static let wrongPassword = "wrong"
    private static let demoEmail = "sam@example.com"
    private static let demoPassword = "orbit"

    private let factory: LabFactory
    private let start: RootSwitchStart
    private let onClose: () -> Void
    // Keeps what the sheet draws until it has slid away.
    private let sheet: PresentedSheet<RootSwitchSheet>
    // `var` because `signIn(email:password:)` keeps its reply's task and Close cancels it.
    @ObservationIgnored private var signInTask: Task<Void, Never>?
    // `var` because `showTabs()` and `showLogin(title:)` switch it.
    package private(set) var root: RootSwitchRoot
    // `var` because each sign in makes new tabs, and `showLogin(title:)` drops them.
    package private(set) var tabs: RootSwitchTabsCoordinator?
    // `var` because a session that ended changes it to "Sign in again".
    package private(set) var loginTitle: String
    // `var` because it is set while a sign in waits for its reply.
    package private(set) var isWorking: Bool
    // `var` because a refused sign in sets it and the next try clears it.
    package private(set) var errorMessage: String?
    // `var` because `presentWhatsNew()` keeps what Waypoint answered.
    package private(set) var queuedOutcome: String?
    // `var` because Sign out sets it, and the alert clears it.
    package var isAskingToSignOut: Bool
    // `var` because the session's end sets it, and the alert clears it.
    package var hasSessionExpired: Bool

    package var isShowingSheet: Bool {
        guard let shop = tabs?.shop else {
            return false
        }
        return sheet.isShowing(over: shop)
    }

    // `LabFactory` makes it, and builds its tabs and screens.
    package init(
        factory: LabFactory,
        start: RootSwitchStart,
        onClose: @escaping () -> Void
    ) {
        self.factory = factory
        self.start = start
        self.onClose = onClose
        sheet = PresentedSheet()
        signInTask = nil
        root = .login
        tabs = nil
        loginTitle = "Welcome back"
        isWorking = false
        errorMessage = nil
        queuedOutcome = nil
        isAskingToSignOut = false
        hasSessionExpired = false
        if start.opensTabs {
            showTabs()
        }
    }

    package func signInWithDemoAccount() {
        signIn(email: Self.demoEmail, password: Self.demoPassword)
    }

    // Asks a stand-in for a server, which refuses the password `wrong`.
    package func signIn(
        email: String,
        password: String
    ) {
        errorMessage = nil
        isWorking = true
        signInTask?.cancel()
        signInTask = Task { [weak self] in
            try? await Task.sleep(for: Self.signInDelay)
            guard !Task.isCancelled else {
                return
            }
            self?.finishSignIn(password: password)
        }
    }

    package func finishSignIn(password: String) {
        isWorking = false
        guard password != Self.wrongPassword else {
            errorMessage = "Email or password is wrong. Try again."
            return
        }
        showTabs()
        if start == .queuedCall {
            presentWhatsNew()
        }
    }

    package func askToSignOut() {
        isAskingToSignOut = true
    }

    // Sign out, once the reader confirmed it.
    package func signOut() {
        showLogin(title: "Welcome back")
    }

    package func showDetails() {
        present(LabDetailsRoute(), as: .details)
    }

    // The session ends while the reader is looking at something: an alert says so first.
    package func expireSession() {
        hasSessionExpired = true
    }

    package func signInAgain() {
        showLogin(title: "Sign in again")
    }

    package func dismissSheet() {
        tabs?.shop.dismiss()
    }

    // Takes the system's own dismissal, a swipe down.
    package func syncSheet(_ isShowing: Bool) {
        guard !isShowing else {
            return
        }
        dismissSheet()
    }

    package func releaseSheet() {
        sheet.release()
    }

    package func close() {
        signInTask?.cancel()
        onClose()
    }

    // The sheet over the tabs: What's new, or the details with the button that ends the session.
    @ViewBuilder
    package func makeSheetFlow() -> some View {
        if let router = sheet.router, let shown = sheet.sheet {
            WaypointStack(router) {
                makeSheetScreen(for: shown)
            }
            .sheetOptions(sheet.options)
        }
    }

    @ViewBuilder
    private func makeSheetScreen(for sheet: RootSwitchSheet) -> some View {
        switch sheet {
        case .whatsNew:
            WhatsNewView(onContinue: dismissSheet)
        case .details:
            RootSwitchDetailsView(demo: self)
        }
    }

    private func showTabs() {
        let tabs = factory.makeRootSwitchTabs(demo: self)
        tabs.router.select(start.tab)
        self.tabs = tabs
        root = .tabs
    }

    // Closes everything over the tabs and shows the login, in one change.
    private func showLogin(title: String) {
        tabs?.router.dismissAll()
        loginTitle = title
        queuedOutcome = nil
        root = .login
        tabs = nil
    }

    // Presents What's new while the tabs still change, as code that reacts to a change would.
    // Waypoint queues the call and runs it once the change is done.
    private func presentWhatsNew() {
        guard let tabs else {
            return
        }
        tabs.router.transaction { change in
            change.select(DemoTab.shop)
            let outcome = tabs.shop.present(WhatsNewRoute(), style: AppSheets.large)
            self.queuedOutcome = outcome.description
        }
        sheet.keep(.whatsNew, presentedBy: tabs.shop)
    }

    private func present<R: Route>(
        _ route: R,
        as sheet: RootSwitchSheet
    ) {
        guard let shop = tabs?.shop else {
            return
        }
        shop.present(route, style: AppSheets.filters)
        self.sheet.keep(sheet, presentedBy: shop)
    }
}
