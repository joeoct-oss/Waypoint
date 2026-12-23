//
//  AccountFactory.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleAddresses
import ExampleCatalog
import ExampleLab
import ExampleNavigation
import ExampleStore
import SwiftUI
import Waypoint

// Builds the Account tab from `AccountDependencies`: the tab's coordinator, Account, orders, the
// wish list, the addresses and the new address form, Settings, the Navigation Lab and its tools,
// and the Lab's screens and demos through `LabFactory`. The coordinator passes in what each screen
// reports, so navigation stays in the coordinator.
package struct AccountFactory {
    // What the feature uses, which its coordinator reads too.
    package let dependencies: AccountDependencies

    // Builds the Lab's screens and demos, which the Account tab shows.
    package var lab: LabFactory {
        LabFactory(dependencies: dependencies.lab)
    }

    package init(dependencies: AccountDependencies) {
        self.dependencies = dependencies
    }

    // The Account tab, opened as `launch` asks. Waypoint makes its router, which the main tabs make
    // the stack every tab shares. Clear all data runs `onClearAllData`.
    package func makeCoordinator(
        launch: LaunchOptions,
        onClearAllData: @escaping () -> Void
    ) -> AccountCoordinator {
        AccountCoordinator(
            factory: self,
            launch: launch,
            onClearAllData: onClearAllData
        )
    }

    // The Lab's demos, whose reviews take `reviewsDelay` to load, or the usual delay for `nil`.
    package func makeLabDemos(reviewsDelay: Duration?) -> LabDemoCoordinator {
        lab.makeDemos(reviewsDelay: reviewsDelay)
    }

    // Edits and deletes a saved address, for the Addresses screen.
    package func makeAddressEditor() -> AddressEditor {
        AddressEditor(
            dependencies: dependencies,
            factory: self
        )
    }

    package func makeAccount(
        onSignIn: @escaping () -> Void,
        onShowOrders: @escaping () -> Void,
        onShowWishlist: @escaping () -> Void,
        onShowAddresses: @escaping () -> Void,
        onShowSettings: @escaping () -> Void
    ) -> AccountView {
        let store = dependencies.store
        return AccountView(
            account: dependencies.session.account,
            onTheirWayCount: dependencies.orders.onTheirWayCount,
            wishlistCount: { store.wishlistProductIDs.count },
            onSignIn: onSignIn,
            onShowOrders: onShowOrders,
            onShowWishlist: onShowWishlist,
            onShowAddresses: onShowAddresses,
            onShowSettings: onShowSettings
        )
    }

    // Asks the server for the orders, and for sign in when the session ended there.
    package func makeOrdersLoader() -> OrdersLoader {
        OrdersLoader(dependencies: dependencies)
    }

    package func makeOrders(
        loader: OrdersLoader,
        onSelect: @escaping (Order) -> Void
    ) -> OrdersView {
        OrdersView(
            orders: dependencies.orders.orders,
            isSessionEnded: loader.isSessionEnded,
            onLoad: loader.load,
            onSelect: onSelect
        )
    }

    package func makeOrder(_ order: Order) -> OrderDetailView {
        OrderDetailView(order: order)
    }

    // The products the store keeps on the wish list, from the catalog.
    package func wishlistProducts() -> [Product] {
        dependencies.catalog.products(withIDs: dependencies.store.wishlistProductIDs)
    }

    // The Products feature's wish list screen, listing `wishlistProducts()`.
    package func makeWishlist() -> AnyView {
        dependencies.wishlistScreen(wishlistProducts())
    }

    package func makeAddresses(
        onAddAddress: @escaping () -> Void,
        onEdit: @escaping (Address) -> Void,
        onDelete: @escaping (Address) -> Void
    ) -> AddressesView {
        AddressesView(
            addresses: dependencies.addresses.addresses,
            onAddAddress: onAddAddress,
            onEdit: onEdit,
            onDelete: onDelete
        )
    }

    // The form for a saved address, writing `draft`.
    package func makeEditAddress(
        draft: AddressDraft,
        onSave: @escaping (Address) -> Void,
        onCancel: @escaping () -> Void
    ) -> EditAddressView {
        EditAddressView(
            draft: draft,
            onSave: onSave,
            onCancel: onCancel
        )
    }

    // The new address form, which always keeps the address, so it doesn't ask.
    package func makeAddAddress(onSave: @escaping (Address) -> Void) -> AddAddressView {
        AddAddressView(
            asksToKeep: false,
            onSave: { address, _ in onSave(address) }
        )
    }

    package func makeSettings(
        onShowLab: @escaping () -> Void,
        onClearAllData: @escaping () -> Void,
        onSignOut: @escaping () -> Void,
        tries: SettingsTries
    ) -> SettingsView {
        let navigationRules = dependencies.rules
        let rules = SettingsRules(
            pushesTwice: navigationRules.duplicatePushRule == .allow,
            queueLimit: navigationRules.queueLimit,
            failureCount: dependencies.issues.failureCount,
            onSetPushesTwice: { navigationRules.setPushesTwice($0) },
            onTryPushTwice: tries.pushTwice,
            onTryMissingPop: tries.missingPop,
            onTryPresentTwice: tries.presentTwice,
            onTryUnrecovered: tries.unrecovered,
            onExpireSession: tries.expireSession
        )
        return SettingsView(
            isSignedIn: dependencies.session.account != nil,
            onShowLab: onShowLab,
            onClearAllData: onClearAllData,
            onSignOut: onSignOut,
            rules: rules
        )
    }

    package func makeLab(
        demos: LabDemoCoordinator,
        onSelectCapability: @escaping (LabCapability) -> Void,
        onSelectStory: @escaping (ViewModelStory) -> Void,
        onSelectTool: @escaping (LabTool) -> Void
    ) -> LabView {
        LabView(
            demos: demos,
            onSelectCapability: onSelectCapability,
            onSelectStory: onSelectStory,
            eventCount: dependencies.events.entries.count,
            onSelectTool: onSelectTool
        )
    }

    // A Lab tool: the window's navigation tree as text, the event log, the link tester or the link
    // catalog.
    @ViewBuilder
    package func makeLabTool(_ tool: LabTool) -> some View {
        switch tool {
        case .navigationTree:
            NavigationTreeView(tree: dependencies.describeTree())
        case .eventLog:
            EventLogView(entries: dependencies.events.entries)
        case .linkTester:
            LinkTesterView(links: dependencies.links)
        case .linkCatalog:
            LinkCatalogView()
        }
    }
}
