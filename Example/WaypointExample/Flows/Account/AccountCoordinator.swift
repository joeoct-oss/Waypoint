//
//  AccountCoordinator.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleLab
import ExampleNavigation
import ExampleServices
import ExampleStore
import SwiftUI
import Waypoint

// The account tab, which `AccountFactory` builds with its screens: the profile at the root (or Sign
// in for a guest), orders, the wish list, addresses and settings pushed above it, and the
// Navigation Lab under settings with a demo of each thing Waypoint does and its tools: the whole
// tree and the event log. Orders, the wish list and Addresses need an account, so the account gate
// asks a guest to sign in first. Add a new address pushes the form; saving keeps the address in the
// address book, which checkout shares, and goes back to the list. Editing one opens the form as a
// sheet this stack's router presents, and deleting one says so in a toast. Sign out, in Settings,
// ends the session and goes back to Account, which then shows the guest prompt; the reader stays in
// the app. Settings also shows the app's navigation rules, and tries the two calls their fallbacks
// recover: going back to a screen that isn't in the stack, and opening sign in while it is up, and
// one no fallback covers, closing the tab's stack, which `onNavigationFailure` counts. Clear all
// data reports to the app coordinator, which clears the store and starts the window over.
//
// The stack runs on Waypoint: `router`, which Waypoint makes and the main tabs make the one stack
// every tab shares, is drawn by `MainTabView` with `WaypointStack` around the tabs. `root` draws
// the tab's root, and each screen above it is an `AccountRoute`, so the journey lines follow the
// reader through Account too.
//
// Conformances:
// - `StackCoordinator`, so Waypoint makes its router and the main tabs make it the shared stack.
// - `Observable` (from `@Observable`), so the account's root redraws when the account changes.
@Observable
package final class AccountCoordinator: StackCoordinator {
    // How long Open Orders twice waits before its second push: long enough for the stack to start
    // the first push, well inside its animation.
    private static let secondPushDelay = Duration.milliseconds(150)

    private let launch: LaunchOptions
    private let addressBook: AddressBook
    private let gate: any SessionAccountGating
    private let links: any LinkReceiving
    private let factory: AccountFactory
    private let onClearAllData: () -> Void
    // Runs the Lab's view and view-model demos, each full screen on a Waypoint stack of its own.
    package let labDemos: LabDemoCoordinator
    // Asks for the orders each time Orders shows, and for sign in when the session ended.
    package let ordersLoader: OrdersLoader
    // Edits and deletes a saved address, with its form in a sheet over Addresses.
    package let addressEditor: AddressEditor

    // The tab's root: the profile, or Sign in for a guest.
    package var root: some View {
        makeAccountFlow()
    }

    // `AccountFactory` makes it, and hands it the feature's dependencies.
    package init(
        factory: AccountFactory,
        launch: LaunchOptions,
        onClearAllData: @escaping () -> Void
    ) {
        let dependencies = factory.dependencies
        addressBook = dependencies.addresses
        addressEditor = factory.makeAddressEditor()
        gate = dependencies.gate
        links = dependencies.tools.links
        ordersLoader = factory.makeOrdersLoader()
        self.factory = factory
        self.onClearAllData = onClearAllData
        self.launch = launch
        labDemos = factory.makeLabDemos(reviewsDelay: launch.labReviewsDelay)
    }

    // Registers the account's screens before the stack is drawn, since the registry is strict and
    // a launch into the Lab pushes them first.
    package func registerDestinations(on router: StackRouter) {
        router.register(AccountRoute.self)
        router.register(EditAddressRoute.self)
    }

    // A launch that opens the Lab starts on it, or on the capability of the demo it runs. The main
    // tabs call it once their shared stack is made, so the path lands on that stack.
    package func openLaunchPath() {
        let path = AccountRoute.launchPath(for: launch)
        guard !path.isEmpty else {
            return
        }
        router.setPath {
            for route in path {
                route
            }
        }
        if let example = launch.labExample {
            showLabExample(example)
        }
    }

    package func makeAccountFlow() -> some View {
        factory.makeAccount(
            onSignIn: { self.showSignIn() },
            onShowOrders: { self.openOrders() },
            onShowWishlist: { self.openWishlist() },
            onShowAddresses: { self.openAddresses() },
            onShowSettings: { self.showSettings() }
        )
        .screenChrome(
            title: MainTab.account.title,
            kind: nil,
            router: router,
            route: nil
        )
    }

    package func makeDestination(for screen: AccountRoute) -> some View {
        makeScreen(for: screen)
            .screenChrome(
                title: screen.title,
                kind: nil,
                router: router,
                route: AnyRoute(screen)
            )
    }

    package func showSignIn() {
        gate.showSignIn(for: .account, then: nil)
    }

    package func openOrders() {
        gate.requireAccount(for: .orders) { self.showOrders() }
    }

    package func showOrders() {
        router.push(AccountRoute.orders)
    }

    package func showOrder(_ order: Order) {
        router.push(AccountRoute.order(order))
    }

    package func openWishlist() {
        gate.requireAccount(for: .wishlist) { self.showWishlist() }
    }

    package func showWishlist() {
        router.push(AccountRoute.wishlist)
    }

    package func openAddresses() {
        gate.requireAccount(for: .addresses) { self.showAddresses() }
    }

    package func showAddresses() {
        router.push(AccountRoute.addresses)
    }

    package func showAddAddress() {
        router.push(AccountRoute.addAddress)
    }

    // Keeps the form's address in the address book and goes back to the list.
    package func addAddress(_ address: Address) {
        addressBook.add(address)
        router.pop()
    }

    package func showEditAddress(_ address: Address) {
        addressEditor.showForm(for: address, over: router)
    }

    package func showSettings() {
        router.push(AccountRoute.settings)
    }

    package func showLab() {
        router.push(AccountRoute.lab)
    }

    package func showLabCapability(_ capability: LabCapability) {
        router.push(AccountRoute.labCapability(capability))
    }

    // Each demo opens full screen on routers of its own, because stacks don't nest. The link,
    // guard and restoration demos run in the shop itself, so they leave the Lab.
    package func showLabExample(_ example: LabExample) {
        guard example.runsInTheShop else {
            labDemos.run(example)
            return
        }
        if let link = example.link {
            links.receive(link)
        } else if let place = example.place {
            factory.dependencies.tools.places.open(place)
        } else {
            openOrders()
        }
    }

    // A wrapper with no router above it can't be shown on the account stack, which is a Waypoint
    // stack, so that story opens full screen in a plain SwiftUI stack instead of being pushed.
    package func showLabStory(_ story: ViewModelStory) {
        guard story != .noRouter else {
            showLabDemo(.noRouter)
            return
        }
        router.push(AccountRoute.labStory(story))
    }

    package func showLabTool(_ tool: LabTool) {
        router.push(AccountRoute.labTool(tool))
    }

    package func showLabDemo(_ demo: LabDemo) {
        labDemos.showDemo(demo)
    }

    // Ends the session and goes back to Account, which then shows the guest prompt.
    package func signOut() {
        gate.signOut()
        router.popToRoot()
    }

    // Settings' "Open Orders twice": pushes Orders, then again while the first push still animates,
    // as a fast double tap would if iOS let both taps through. The duplicate push rule decides:
    // `.skipWhileInFlight` skips the second, `.allow` pushes Orders twice.
    package func showPushTwice() {
        router.push(AccountRoute.orders)
        Task { [router] in
            try? await Task.sleep(for: Self.secondPushDelay)
            router.push(AccountRoute.orders)
        }
    }

    // Settings' "Go back to Orders": Orders isn't in the stack, so the call fails and the app's
    // fallback pops to Account instead, which the issue banner and the event log show.
    package func showMissingPop() {
        router.popTo(AccountRoute.orders)
    }

    // Settings' "Open sign in twice": the second present fails because sign in is already up, and
    // the app's fallback replaces the first sheet with the second in one change.
    package func showPresentTwice() {
        gate.showSignIn(for: .account, then: nil)
        gate.showSignIn(for: .account, then: nil)
    }

    // Settings' "Close the Account tab": the tab's stack wasn't presented, so `dismissFlow` has
    // nothing to dismiss. No fallback covers it, so the configuration's `onNavigationFailure`
    // counts it.
    package func showUnrecovered() {
        router.dismissFlow()
    }

    package func clearAllData() {
        onClearAllData()
    }

    @ViewBuilder
    private func makeScreen(for screen: AccountRoute) -> some View {
        switch screen {
        case .orders:
            makeOrdersFlow()
        case .order(let order):
            factory.makeOrder(order)
        case .wishlist:
            factory.makeWishlist()
        case .addresses:
            makeAddressesFlow()
        case .addAddress:
            factory.makeAddAddress(onSave: { self.addAddress($0) })
        case .settings:
            makeSettingsFlow()
        case .lab:
            makeLabFlow()
        case .labCapability(let capability):
            makeLabCapabilityFlow(capability)
        case .labStory(let story):
            makeLabStoryFlow(story)
        case .labTool(let tool):
            factory.makeLabTool(tool)
        }
    }

    private func makeOrdersFlow() -> some View {
        factory.makeOrders(loader: ordersLoader) { order in
            self.showOrder(order)
        }
    }

    private func makeAddressesFlow() -> some View {
        factory.makeAddresses(
            onAddAddress: { self.showAddAddress() },
            onEdit: { address in self.showEditAddress(address) },
            onDelete: { address in self.addressEditor.delete(address) }
        )
    }

    private func makeSettingsFlow() -> some View {
        factory.makeSettings(
            onShowLab: { self.showLab() },
            onClearAllData: { self.clearAllData() },
            onSignOut: { self.signOut() },
            tries: SettingsTries(
                pushTwice: { self.showPushTwice() },
                missingPop: { self.showMissingPop() },
                presentTwice: { self.showPresentTwice() },
                unrecovered: { self.showUnrecovered() },
                expireSession: { self.ordersLoader.expireSession() }
            )
        )
    }

    private func makeLabFlow() -> some View {
        factory.makeLab(
            demos: labDemos,
            onSelectCapability: { capability in self.showLabCapability(capability) },
            onSelectStory: { self.showLabStory($0) },
            onSelectTool: { self.showLabTool($0) }
        )
    }

    private func makeLabCapabilityFlow(_ capability: LabCapability) -> some View {
        factory.lab.makeCapability(
            capability,
            demos: labDemos,
            onRun: { example in self.showLabExample(example) },
            onShowLog: { self.showLabTool(.eventLog) }
        )
    }

    private func makeLabStoryFlow(_ story: ViewModelStory) -> some View {
        factory.lab.makeStory(
            story,
            demos: labDemos,
            onTry: { self.showLabDemo(.style($0)) },
            onOpenLateResult: { self.showLabDemo(.lateResult) }
        )
    }
}
