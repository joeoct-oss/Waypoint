//
//  LabFactory.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleStore
import SwiftUI
import Waypoint

// Builds the Navigation Lab from `LabDependencies`: the coordinator that runs its demos, the Detail
// push, Tabs and Sheet stories' coordinators and their child coordinators, each on the Lab's
// navigation configuration, and every Lab screen the Account tab and those coordinators show. The
// coordinators pass in what each screen reports, so navigation stays in the coordinators.
package struct LabFactory {
    private let dependencies: LabDependencies

    package init(dependencies: LabDependencies) {
        self.dependencies = dependencies
    }

    // The Lab's demos. `reviewsDelay` is how long the demo reviews take to load; `nil` keeps the
    // usual delay.
    package func makeDemos(reviewsDelay: Duration? = nil) -> LabDemoCoordinator {
        LabDemoCoordinator(
            factory: self,
            dependencies: dependencies,
            reviewsDelay: reviewsDelay
        )
    }

    package func makeDetailPush(onClose: @escaping () -> Void) -> DetailPushCoordinator {
        DetailPushCoordinator(
            factory: self,
            navigation: dependencies.navigation,
            onClose: onClose
        )
    }

    package func makeDetailPushFlow(_ demo: DetailPushCoordinator) -> DetailPushFlowView {
        DetailPushFlowView(demo: demo)
    }

    // Write a review for `product`, the child flow Detail push pushes on its own stack.
    package func makeDetailReview(for product: Product) -> DetailReviewCoordinator {
        DetailReviewCoordinator(
            product: product,
            factory: self
        )
    }

    package func makeTabsDemo(onClose: @escaping () -> Void) -> TabsDemoCoordinator {
        TabsDemoCoordinator(
            factory: self,
            navigation: dependencies.navigation,
            onClose: onClose
        )
    }

    // The coordinator of `tab` in the Tabs story, which holds `demo` without keeping it alive.
    package func makeTabsDemoTab(
        _ tab: DemoTab,
        demo: TabsDemoCoordinator
    ) -> TabsDemoTabCoordinator {
        TabsDemoTabCoordinator(
            tab: tab,
            demo: demo,
            factory: self
        )
    }

    package func makeSheetDemo(onClose: @escaping () -> Void) -> SheetDemoCoordinator {
        SheetDemoCoordinator(
            navigation: dependencies.navigation,
            onClose: onClose
        )
    }

    // The demo whose sheet the reader resizes.
    package func makeDetailsSheet(onClose: @escaping () -> Void) -> DetailsSheetCoordinator {
        DetailsSheetCoordinator(
            navigation: dependencies.navigation,
            events: dependencies.events,
            onClose: onClose
        )
    }

    package func makeDetailsSheetFlow(_ demo: DetailsSheetCoordinator) -> DetailsSheetFlowView {
        DetailsSheetFlowView(demo: demo)
    }

    // The root switch demo, opened on the login or on its tabs as `start` says.
    package func makeRootSwitch(
        start: RootSwitchStart,
        onClose: @escaping () -> Void
    ) -> RootSwitchCoordinator {
        RootSwitchCoordinator(
            factory: self,
            start: start,
            onClose: onClose
        )
    }

    package func makeRootSwitchFlow(_ demo: RootSwitchCoordinator) -> RootSwitchFlowView {
        RootSwitchFlowView(demo: demo)
    }

    // The tabs the root switch shows once the reader signed in, made new for each sign in.
    package func makeRootSwitchTabs(demo: RootSwitchCoordinator) -> RootSwitchTabsCoordinator {
        RootSwitchTabsCoordinator(
            factory: self,
            navigation: dependencies.navigation,
            demo: demo
        )
    }

    // The coordinator of one of those tabs, which holds `demo` without keeping it alive.
    package func makeRootSwitchTab(
        _ tab: DemoTab,
        demo: RootSwitchCoordinator?
    ) -> RootSwitchTabCoordinator {
        RootSwitchTabCoordinator(
            tab: tab,
            demo: demo,
            factory: self
        )
    }

    package func makeRootSwitchScreen(
        tab: DemoTab,
        demo: RootSwitchCoordinator
    ) -> RootSwitchTabView {
        RootSwitchTabView(
            tab: tab,
            products: dependencies.catalog.products,
            demo: demo
        )
    }

    // One capability's demos. Run and Event log report `onRun` and `onShowLog`.
    package func makeCapability(
        _ capability: LabCapability,
        demos: LabDemoCoordinator,
        onRun: @escaping (LabExample) -> Void,
        onShowLog: @escaping () -> Void
    ) -> LabCapabilityView {
        LabCapabilityView(
            capability: capability,
            demos: demos,
            onRun: onRun,
            onShowLog: onShowLog
        )
    }

    // A Views and view models story's screen. Navigation style's Try reports `onTry`, and the late
    // result story's Open reports `onOpenLateResult`. The no-router story is reached here only
    // when the account stack is above it; the Lab opens it full screen instead.
    @ViewBuilder
    package func makeStory(
        _ story: ViewModelStory,
        demos: LabDemoCoordinator,
        onTry: @escaping (NavigationStyle) -> Void,
        onOpenLateResult: @escaping () -> Void
    ) -> some View {
        switch story {
        case .style:
            NavigationStyleView(onTry: onTry)
        case .lateResult:
            LateResultView(
                demos: demos,
                onOpen: onOpenLateResult
            )
        case .noRouter:
            makeNoRouter()
        case .preview:
            PreviewHelpView()
        }
    }

    package func makeNoRouter() -> NoRouterView {
        NoRouterView()
    }

    // The navigator demo's model on `router`, which declares the demo shop on that stack.
    package func makeProductModel(
        on router: StackRouter,
        reviewsDelay: Duration,
        onLateOutcome: @escaping (NavigationOutcome) -> Void
    ) -> LabProductModel {
        LabProductModel(
            navigation: router.navigator(for: LabShopFlow.self),
            reviewsDelay: reviewsDelay,
            onLateOutcome: onLateOutcome
        )
    }

    package func makeOutputsProduct(onBuy: @escaping () -> Void) -> OutputsProductView {
        OutputsProductView(onBuy: onBuy)
    }

    package func makeNavigatorProduct(model: LabProductModel) -> NavigatorProductView {
        NavigatorProductView(model: model)
    }

    package func makeWrapperProduct() -> WrapperProductView {
        WrapperProductView()
    }

    package func makeLabCart() -> LabCartView {
        LabCartView()
    }

    package func makeLabReviews() -> LabReviewsView {
        LabReviewsView()
    }

    package func makeTabsDemoFlow(_ demo: TabsDemoCoordinator) -> TabsDemoFlowView {
        TabsDemoFlowView(demo: demo)
    }

    // One tab's screen of the Tabs story.
    package func makeTabsDemoScreen(
        tab: DemoTab,
        selection: DemoTab,
        showsAllTabs: Bool,
        actions: TabsDemoActions
    ) -> TabsDemoView {
        TabsDemoView(
            tab: tab,
            selection: selection,
            showsAllTabs: showsAllTabs,
            actions: actions
        )
    }

    // The product a tab pushed: the catalog's first, or nothing when it has none.
    @ViewBuilder
    package func makeTabsDemoProduct(in tab: DemoTab) -> some View {
        if let product = dependencies.catalog.products.first {
            TabsDemoProductView(
                product: product,
                tab: tab
            )
        }
    }

    // The Sheet story's stack, with the sheets and covers it presents.
    package func makeSheetDemoFlow(_ demo: SheetDemoCoordinator) -> SheetDemoStack {
        SheetDemoStack(
            demo: demo,
            router: demo.router,
            level: nil
        )
    }

    package func makeDetailPushList(
        onSelect: @escaping (Product) -> Void,
        onClose: @escaping () -> Void
    ) -> DetailPushListView {
        DetailPushListView(
            products: dependencies.catalog.products,
            onSelect: onSelect,
            onClose: onClose
        )
    }

    // The product with the route's id, or `nil` when the catalog has none. `postedReview` is the
    // stars a posted review gave it.
    package func makeDetailPushProduct(
        for route: DetailProductRoute,
        postedReview: (Product) -> Int?,
        onAddToCart: @escaping (Product) -> Void,
        onBackToCart: @escaping () -> Void,
        onWriteReview: @escaping (Product) -> Void
    ) -> DetailPushProductView? {
        guard let product = dependencies.catalog.product(id: route.productID) else {
            return nil
        }
        return DetailPushProductView(
            product: product,
            postedReview: postedReview(product),
            onAddToCart: { onAddToCart(product) },
            onBackToCart: onBackToCart,
            onWriteReview: { onWriteReview(product) }
        )
    }

    // The cart of the route's product, or `nil` when the catalog has none.
    package func makeDetailPushCart(for route: DetailCartRoute) -> DetailPushCartView? {
        guard let product = dependencies.catalog.product(id: route.productID) else {
            return nil
        }
        return DetailPushCartView(product: product)
    }

    package func makeDetailReviewRating(onRate: @escaping (Int) -> Void) -> DetailReviewRatingView {
        DetailReviewRatingView(onRate: onRate)
    }

    package func makeDetailReviewNote(rating: Int) -> DetailReviewNoteView {
        DetailReviewNoteView(rating: rating)
    }
}
