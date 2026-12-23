//
//  LabDemoCoordinator.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleServices
import SwiftUI
import Waypoint

// Runs the Lab's demos, presented full screen over the Lab: the view and view-model demos, and the
// Detail push flow, which `DetailPushCoordinator` runs, the details sheet, and the root switch.
// Each product demo is the small `LabShopFlow` on a Waypoint stack of its own, because stacks don't
// nest, and Detail push is `DetailPushFlow`, drawn by its coordinator's own `view`. Tabs is
// `TabsDemoCoordinator`'s tab container, and Sheet is `SheetDemoCoordinator`'s stack with the
// sheets and covers it presents. Detail push's coordinator makes its own router, which Waypoint
// drops once this coordinator lets it go. Every other product demo gets a fresh router, which this
// coordinator owns while the demo is up and drops once it has closed, so a navigator that outlives
// the demo has no router left. The no-router demo runs in a plain SwiftUI stack instead: the
// account stack above the Lab is a Waypoint stack, so only a cover, which sits outside it, has no
// router above its view. The cover stays plain SwiftUI until Waypoint's presentations are built.
//
// Conformances:
// - `Observable` (from `@Observable`), so the Lab redraws when a demo opens or closes, and when a
//   late result arrives.
@Observable
package final class LabDemoCoordinator {
    private static let shopFlowID = FlowID("labShop")
    private static let shownLines = 4
    private static let defaultReviewsDelay = Duration.milliseconds(2500)

    private let factory: LabFactory
    private let navigation: NavigationConfiguration
    private let reviewsDelay: Duration
    private let events: EventLog
    private let flowWatch: FlowWatch
    // `var` because the Lab's switch sets it with `setKind(_:)`.
    package private(set) var kind: FlowKind
    // `var` because `run(_:)` starts a run and `releaseDemo()` ends it.
    private var lastRun: LabRun?
    // `var` because `showDemo(_:)` and `dismissDemo()` change it, and `syncDemo(_:)` takes the
    // system's own dismissal.
    package private(set) var presentedDemo: LabDemo?
    // `var` because `showDemo(_:)` makes a fresh router for each demo and `releaseDemo()` drops it.
    package private(set) var router: StackRouter?
    // `var` because `showDemo(_:)` makes the navigator demo's model and `releaseDemo()` drops it.
    package private(set) var productModel: LabProductModel?
    // `var` because `showDemo(_:)` makes the Detail push coordinator and `releaseDemo()` drops it.
    package private(set) var detailPush: DetailPushCoordinator?
    // `var` because `showDemo(_:)` makes the Tabs story's coordinator and `releaseDemo()` drops it.
    package private(set) var tabsDemo: TabsDemoCoordinator?
    // `var` because `showDemo(_:)` makes the Sheet story's coordinator and `releaseDemo()` drops
    // it.
    package private(set) var sheetDemo: SheetDemoCoordinator?
    // `var` because `showDemo(_:)` makes the details sheet's coordinator and `releaseDemo()` drops
    // it.
    package private(set) var detailsSheet: DetailsSheetCoordinator?
    // `var` because `showDemo(_:)` makes the root switch's coordinator and `releaseDemo()` drops
    // it.
    package private(set) var rootSwitch: RootSwitchCoordinator?
    // `var` because `recordLateOutcome(_:)` keeps the newest result a closed demo's model reported.
    package private(set) var lateOutcome: String?

    // The last demo that ran, once it has closed.
    package var finishedRun: LabRun? {
        lastRun?.ended == nil ? nil : lastRun
    }

    private var closeItem: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Close", systemImage: "xmark") { self.dismissDemo() }
                .accessibilityIdentifier(Identifiers.labDemoClose)
        }
    }

    // `LabFactory` makes it. `reviewsDelay` is how long the demo reviews take to load; `nil` keeps
    // the usual delay.
    package init(
        factory: LabFactory,
        dependencies: LabDependencies,
        reviewsDelay: Duration?
    ) {
        self.factory = factory
        navigation = dependencies.navigation
        events = dependencies.events
        flowWatch = dependencies.flowWatch
        kind = .swiftUI
        lastRun = nil
        self.reviewsDelay = reviewsDelay ?? Self.defaultReviewsDelay
        presentedDemo = nil
        router = nil
        productModel = nil
        detailPush = nil
        tabsDemo = nil
        sheetDemo = nil
        detailsSheet = nil
        rootSwitch = nil
        lateOutcome = nil
    }

    @ViewBuilder
    package func makeDemoFlow(for demo: LabDemo) -> some View {
        switch demo {
        case .noRouter:
            makeNoRouterFlow()
        case .detailPush, .detailPushOnProduct, .detailPushOnCart:
            makeDetailPushFlow()
        case .tabs:
            makeTabsFlow()
        case .sheet:
            makeSheetFlow()
        case .detailsSheet:
            makeDetailsSheetFlow()
        case .rootSwitch:
            makeRootSwitchFlow()
        case .own(let demo):
            factory.makeOwnDemo(demo, onClose: { self.dismissDemo() })
        case .style(let style):
            makeShopFlow { self.makeStyleFlow(style) }
        case .lateResult:
            makeShopFlow { self.makeNavigatorFlow() }
        }
    }

    package func setKind(_ kind: FlowKind) {
        self.kind = kind
    }

    // Runs one of the Lab's demos, and keeps when, so the Lab can show what it did once it has
    // closed. A demo that is Soon does nothing.
    package func run(_ example: LabExample) {
        guard example.isReady(in: kind), let demo = example.demo else {
            return
        }
        lastRun = LabRun(
            example: example,
            started: Date(),
            ended: nil
        )
        showDemo(demo)
    }

    // The newest calls the event log has from `run`, oldest first.
    package func lines(of run: LabRun) -> [String] {
        let entries = events.entries.filter { entry in run.includes(entry.date) }
        return entries.prefix(Self.shownLines).reversed().map(\.text)
    }

    // Only the Views and view models demos run on the router made here, with the product model. The
    // others make their own routers.
    package func showDemo(_ demo: LabDemo) {
        let router = demo.usesSharedRouter ? makeRouter() : nil
        lateOutcome = nil
        detailPush = makeDetailPushDemo(for: demo)
        tabsDemo = demo == .tabs ? makeTabsDemo() : nil
        sheetDemo = demo == .sheet ? makeSheetDemo() : nil
        detailsSheet = demo == .detailsSheet ? makeDetailsSheetDemo() : nil
        rootSwitch = makeRootSwitchDemo(for: demo)
        productModel = router.map { makeProductModel($0) }
        self.router = router
        presentedDemo = demo
    }

    package func dismissDemo() {
        presentedDemo = nil
    }

    package func syncDemo(_ demo: LabDemo?) {
        presentedDemo = demo
    }

    // Drops the closed demo's router and model, once the cover has gone.
    package func releaseDemo() {
        router = nil
        productModel = flowWatch.release(productModel)
        detailPush = flowWatch.release(detailPush)
        tabsDemo = flowWatch.release(tabsDemo)
        sheetDemo = flowWatch.release(sheetDemo)
        detailsSheet = flowWatch.release(detailsSheet)
        rootSwitch = flowWatch.release(rootSwitch)
        lastRun = lastRun?.ending(at: Date())
    }

    package func recordLateOutcome(_ outcome: NavigationOutcome) {
        lateOutcome = outcome.description
    }

    // A product demo: `root` on the demo's own stack, with Close.
    @ViewBuilder
    private func makeShopFlow<Root: View>(@ViewBuilder root: () -> Root) -> some View {
        if let router {
            WaypointStack(flow: LabShopFlow.self, router: router) {
                root()
                    .destination(LabCartRoute.self) { _ in self.factory.makeLabCart() }
                    .destination(LabReviewsRoute.self) { _ in self.factory.makeLabReviews() }
                    .toolbar { closeItem }
            }
        }
    }

    @ViewBuilder
    private func makeDetailPushFlow() -> some View {
        if let detailPush {
            factory.makeDetailPushFlow(detailPush)
        }
    }

    // The Tabs story's tab container; each tab has Close.
    @ViewBuilder
    private func makeTabsFlow() -> some View {
        if let tabsDemo {
            factory.makeTabsDemoFlow(tabsDemo)
        }
    }

    // The Sheet story's stack, with the sheets and covers it presents.
    @ViewBuilder
    private func makeSheetFlow() -> some View {
        if let sheetDemo {
            factory.makeSheetDemoFlow(sheetDemo)
        }
    }

    @ViewBuilder
    private func makeDetailsSheetFlow() -> some View {
        if let detailsSheet {
            factory.makeDetailsSheetFlow(detailsSheet)
        }
    }

    @ViewBuilder
    private func makeRootSwitchFlow() -> some View {
        if let rootSwitch {
            factory.makeRootSwitchFlow(rootSwitch)
        }
    }

    // Detail push, opened on its list, on a product, or on the cart above that product.
    private func makeDetailPushDemo(for demo: LabDemo) -> DetailPushCoordinator? {
        guard let start = demo.detailPushStart else {
            return nil
        }
        let detailPush = factory.makeDetailPush(onClose: { self.dismissDemo() })
        detailPush.open(at: start)
        return detailPush
    }

    private func makeDetailsSheetDemo() -> DetailsSheetCoordinator {
        factory.makeDetailsSheet(onClose: { self.dismissDemo() })
    }

    private func makeRootSwitchDemo(for demo: LabDemo) -> RootSwitchCoordinator? {
        guard case .rootSwitch(let start) = demo else {
            return nil
        }
        return factory.makeRootSwitch(
            start: start,
            onClose: { self.dismissDemo() }
        )
    }

    private func makeSheetDemo() -> SheetDemoCoordinator {
        factory.makeSheetDemo(onClose: { self.dismissDemo() })
    }

    private func makeTabsDemo() -> TabsDemoCoordinator {
        factory.makeTabsDemo(onClose: { self.dismissDemo() })
    }

    // A plain SwiftUI stack, so the view's `@StackNavigation` finds no Waypoint stack above it.
    private func makeNoRouterFlow() -> some View {
        NavigationStack {
            factory.makeNoRouter()
                .navigationTitle(ViewModelStory.noRouter.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { closeItem }
        }
    }

    @ViewBuilder
    private func makeStyleFlow(_ style: NavigationStyle) -> some View {
        switch style {
        case .outputs:
            makeOutputsFlow()
        case .navigator:
            makeNavigatorFlow()
        case .wrappers:
            makeWrappersFlow()
        }
    }

    private func makeOutputsFlow() -> some View {
        factory.makeOutputsProduct(onBuy: { self.showCart() })
            .navigationTitle(LabProductContent.product.name)
            .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func makeNavigatorFlow() -> some View {
        if let productModel {
            factory.makeNavigatorProduct(model: productModel)
                .navigationTitle(LabProductContent.product.name)
                .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func makeWrappersFlow() -> some View {
        factory.makeWrapperProduct()
            .navigationTitle(LabProductContent.product.name)
            .navigationBarTitleDisplayMode(.inline)
    }

    private func makeRouter() -> StackRouter {
        StackRouter(
            flow: Self.shopFlowID,
            configuration: navigation
        )
    }

    private func makeProductModel(_ router: StackRouter) -> LabProductModel {
        factory.makeProductModel(
            on: router,
            reviewsDelay: reviewsDelay,
            onLateOutcome: { self.recordLateOutcome($0) }
        )
    }

    private func showCart() {
        router?.push(LabCartRoute())
    }
}
