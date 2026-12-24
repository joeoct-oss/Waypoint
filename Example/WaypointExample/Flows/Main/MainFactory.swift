//
//  MainFactory.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleAccount
import ExampleAuth
import ExampleCart
import ExampleDesignSystem
import ExampleNavigation
import ExampleProducts
import ExampleServices
import ExampleStore
import Waypoint

// Builds the main tabs from the app's services: the main coordinator, its tab router, the account
// gate and the navigation rules, and each tab's coordinator from its feature's dependency struct,
// through that feature's factory. The main coordinator passes in what each tab reports, so moving
// between tabs stays in the main coordinator.
struct MainFactory {
    private let services: AppServices
    private let launch: LaunchOptions
    // The window's toaster, which Cart and Account show their toasts on.
    let toaster: Toaster

    var developer: DeveloperSettings {
        services.developer
    }

    init(
        services: AppServices,
        launch: LaunchOptions
    ) {
        self.services = services
        self.launch = launch
        toaster = Toaster()
    }

    // The main tabs. Clear all data runs `onClearAllData`.
    func makeCoordinator(onClearAllData: @escaping () -> Void) -> MainCoordinator {
        MainCoordinator(
            factory: self,
            issues: services.issues,
            onClearAllData: onClearAllData
        )
    }

    // The tabs around one stack every tab shares: Shop first, or Account for a launch into the
    // Lab. The tab bar pops nothing on a second tap, as before every tab ran on Waypoint.
    func makeTabRouter() -> TabRouter<MainTab> {
        let tabs = TabRouter(
            selection: launch.opensLab ? MainTab.account : .shop,
            stacks: .shared,
            popsToRootOnReselect: false,
            configuration: services.navigation
        )
        tabs.setPresentationDefaults(AppSheets.defaults)
        return tabs
    }

    // The gate that presents the accounts sheet over `tabs` when an action needs an account.
    func makeGate(tabs: TabRouter<MainTab>) -> AccountGate {
        AccountGate(
            session: services.session,
            factory: AuthFactory(dependencies: services.authDependencies()),
            tabs: tabs
        )
    }

    // The window's link inbox. The main tabs connect to it once they exist.
    func makeLinks() -> LinkInbox {
        services.makeLinkInbox(toaster: toaster)
    }

    // Saves the window's place. The main tabs connect to it once they exist.
    func makePlaces() -> PlaceKeeper {
        services.makePlaceKeeper(toaster: toaster)
    }

    func makeRules(tabs: TabRouter<MainTab>) -> NavigationRules {
        NavigationRules(tabs: tabs)
    }

    // Shop, which plays the launch's product steps the first time it appears.
    func makeShop(
        gate: AccountGate,
        cart: ProductsCart
    ) -> ProductsCoordinator {
        makeProductsFactory(gate: gate).makeCoordinator(
            start: .browse(launch.shopSteps),
            cart: cart
        )
    }

    func makeSearch(
        gate: AccountGate,
        cart: ProductsCart
    ) -> ProductsCoordinator {
        makeProductsFactory(gate: gate).makeCoordinator(
            start: .search,
            cart: cart
        )
    }

    // The Cart tab. Keep shopping runs `onShopMore`, and View order `onViewOrder`.
    func makeCart(
        gate: AccountGate,
        onShopMore: @escaping () -> Void,
        onViewOrder: @escaping (Order) -> Void
    ) -> CartCoordinator {
        CartFactory(dependencies: services.cartDependencies(gate: gate, toaster: toaster))
            .makeCoordinator(onShopMore: onShopMore, onViewOrder: onViewOrder)
    }

    // The Account tab, with the Lab, whose tools show the window's `tools`. Clear all data runs
    // `onClearAllData`.
    func makeAccount(
        gate: AccountGate,
        rules: NavigationRules,
        tools: WindowTools,
        onClearAllData: @escaping () -> Void
    ) -> AccountCoordinator {
        let dependencies = services.accountDependencies(
            gate: gate,
            rules: rules,
            toaster: toaster,
            links: tools.links,
            places: tools.places,
            describeTree: tools.describeTree
        )
        return AccountFactory(dependencies: dependencies).makeCoordinator(
            launch: launch,
            onClearAllData: onClearAllData
        )
    }

    // Draws the accounts flow `auth`, in the sheet the gate presents over the tabs.
    func makeAuthFlow(_ auth: AuthCoordinator) -> AuthFlowView {
        AuthFlowView(auth: auth)
    }

    private func makeProductsFactory(gate: AccountGate) -> ProductsFactory {
        ProductsFactory(dependencies: services.productsDependencies(gate: gate, launch: launch))
    }
}

// What one window gives the Lab's tools: its link inbox, its saved place and its navigation tree as
// text.
struct WindowTools {
    let links: any LinkReceiving
    let places: any PlaceKeeping
    let describeTree: () -> String
}
