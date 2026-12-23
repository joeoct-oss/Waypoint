//
//  AppServices.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleAccount
import ExampleAuth
import ExampleCart
import ExampleDesignSystem
import ExampleLab
import ExampleNavigation
import ExampleProducts
import ExampleServices
import ExampleStore
import Waypoint

// The one container: the services every window shares, made once by the `App` and handed to each
// window's app coordinator. It holds the product catalog, the local store, the session, the saved
// addresses, the orders, the auth service, and the navigation configuration each stack router gets,
// which logs to the unified log, logs navigation issues to `issues` and every call to `events`, and
// counts in `issues` each call that failed with no fallback to recover it (`onNavigationFailure`).
// When a UI test links to a route with no destination, the configuration's registry lists that
// route, so the router lets the push through and the stack shows its missing-destination screen.
//
// Each feature's dependency struct comes from one method here, so a feature's needs are listed in
// one place and a test passes fakes the same way. The coordinators still take their services one
// by one until they move onto these structs. Every service here
// lives as long as the app; what lives for one flow or one screen never goes in here. `clearAll()`
// removes everything the app keeps, signs the reader out and puts the sample addresses back.
final class AppServices {
    let catalog: any ProductCatalog
    let store: LocalStore
    let session: Session
    let addresses: AddressBook
    let orders: OrderBook
    let auth: any AuthService
    let issues: IssueLog
    let events: EventLog
    let journey: Journey
    let flowWatch: FlowWatch
    let developer: DeveloperSettings
    let navigation: NavigationConfiguration

    // What the routes' keys have wrong, which the Lab's Issues lists.
    private var launchChecks: [String] {
        (navigation.registry.problems + PlaceRoutes.problems).map { problem in "\(problem)" }
    }

    init(
        launch: LaunchOptions,
        store: LocalStore = LocalStore(),
        catalog: (any ProductCatalog)? = nil
    ) {
        if launch.clearsData {
            store.clearAll()
        }
        let session = Session(store: store)
        if launch.signsIn {
            session.signIn(.sample)
        }
        self.catalog = catalog ?? Self.makeCatalog(for: launch)
        self.store = store
        self.session = session
        addresses = AddressBook(store: store)
        orders = OrderBook(store: store)
        auth = MockAuthService(store: store)
        let issues = IssueLog()
        let developer = DeveloperSettings(store: store)
        let events = EventLog(onRecord: { entry in developer.check(entry) })
        let journey = Journey()
        let logs = AppLogs(issues: issues, events: events, journey: journey)
        let logging = Self.makeLogging(to: logs, preferences: developer.preferences)
        self.issues = issues
        self.events = events
        self.journey = journey
        self.developer = developer
        flowWatch = FlowWatch()
        navigation = NavigationConfiguration(
            logging: logging,
            registry: Self.makeRegistry(for: launch),
            onNavigationFailure: { issues.recordFailure($0) }
        )
    }

    // Debug builds write to the unified log from the level the developer settings pick, `.info` at
    // first, with route values unless they hide them, so Xcode's console and Console.app show the
    // reader's journey: one box per change. The routers log from `.debug`, so the Lab's event log
    // also gets each call's own line (push, skip, queue, ignore). `.debug` adds those lines, and a
    // box with every field of each visit, to the console. Release builds keep the defaults:
    // `.notice` and above, with route values hidden.
    private static func makeLogging(
        to logs: AppLogs,
        preferences: DeveloperPreferences
    ) -> LogConfiguration {
        #if DEBUG
            let handler = AppLogHandler(systemLevel: preferences.logLevel.logLevel, logs: logs)
            return LogConfiguration(
                handler: handler,
                minimumLevel: .debug,
                revealsPrivateValues: preferences.revealsValues
            )
        #else
            let handler = AppLogHandler(systemLevel: .notice, logs: logs)
            return LogConfiguration(handler: handler)
        #endif
    }

    // The sample products, or the ones that don't load at first when a UI test asks for them.
    private static func makeCatalog(for launch: LaunchOptions) -> any ProductCatalog {
        launch.failsFirstProductLoad ? UnsteadyCatalog() : SampleCatalog()
    }

    private static func makeRegistry(for launch: LaunchOptions) -> RouteRegistry {
        guard launch.linksToMissingDestination else {
            return .strict
        }
        return RouteRegistry.strict.registering(ProductReviewsRoute.self)
    }

    // What Shop and Search use. `launch` is the window's, so its link settings reach the products
    // stacks.
    func productsDependencies(
        gate: any SheetAccountGating,
        launch: LaunchOptions
    ) -> ProductsDependencies {
        let products = ProductsNavigation(
            configuration: navigation,
            usesSystemLinks: launch.usesSystemLinks,
            linksToMissingDestination: launch.linksToMissingDestination
        )
        return ProductsDependencies(
            catalog: catalog,
            store: store,
            gate: gate,
            navigation: products,
            flowWatch: flowWatch,
            cartScreen: { FeatureScreens.cart($0) }
        )
    }

    // What the Cart tab and checkout use.
    func cartDependencies(
        gate: any AccountGating,
        toaster: Toaster = Toaster()
    ) -> CartDependencies {
        CartDependencies(
            catalog: catalog,
            store: store,
            addresses: addresses,
            gate: gate,
            orders: orders,
            toaster: toaster,
            flowWatch: flowWatch
        )
    }

    // What the Account tab uses, the Navigation Lab's included. `describeTree` gives the window's
    // navigation tree as text, for the Lab's tree tool, `links` is the window's inbox, for its link
    // tester, and `places` saves the window's place, for its restoration tool.
    func accountDependencies(
        gate: AccountGate,
        rules: NavigationRules,
        toaster: Toaster = Toaster(),
        links: (any LinkReceiving)? = nil,
        places: (any PlaceKeeping)? = nil,
        describeTree: @escaping () -> String
    ) -> AccountDependencies {
        let tools = LabToolbox(
            events: events,
            journey: journey,
            flowWatch: flowWatch,
            developer: developer,
            links: links ?? makeLinkInbox(toaster: toaster),
            places: places ?? makePlaceKeeper(toaster: toaster),
            launchChecks: launchChecks,
            describeTree: describeTree
        )
        return AccountDependencies(
            catalog: catalog,
            session: session,
            store: store,
            addresses: addresses,
            orders: orders,
            toaster: toaster,
            gate: gate,
            rules: rules,
            issues: issues,
            lab: labDependencies(),
            tools: tools,
            wishlistScreen: { FeatureScreens.wishlist($0) }
        )
    }

    // A window's link inbox, which shows what each link did on that window's `toaster`.
    func makeLinkInbox(toaster: Toaster) -> LinkInbox {
        let linkServices = LinkInboxServices(
            session: session,
            store: store,
            orders: orders,
            catalog: catalog,
            events: events
        )
        return LinkInbox(
            services: linkServices,
            toaster: toaster
        )
    }

    // Saves a window's place, and says on that window's `toaster` what came back.
    func makePlaceKeeper(toaster: Toaster) -> PlaceKeeper {
        let placeServices = PlaceServices(
            store: store,
            session: session,
            catalog: catalog,
            developer: developer,
            events: events
        )
        return PlaceKeeper(
            services: placeServices,
            toaster: toaster
        )
    }

    // What the accounts sheet uses: sign in, create account and reset password.
    func authDependencies() -> AuthDependencies {
        AuthDependencies(
            session: session,
            service: auth,
            flowWatch: flowWatch
        )
    }

    // What the Navigation Lab's demo flows use.
    func labDependencies() -> LabDependencies {
        LabDependencies(
            catalog: catalog,
            navigation: navigation,
            events: events,
            flowWatch: flowWatch
        )
    }

    func clearAll() {
        store.clearAll()
        session.signOut()
        addresses.reload()
        orders.reload()
        developer.reload()
    }
}

extension ConsoleLevel {
    fileprivate var logLevel: LogLevel {
        switch self {
        case .debug:
            return .debug
        case .info:
            return .info
        case .notice:
            return .notice
        case .error:
            return .error
        }
    }
}
