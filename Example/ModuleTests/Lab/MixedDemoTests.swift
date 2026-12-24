//
//  MixedDemoTests.swift
//  ExampleLabTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleLab
import ExampleStore
import ExampleTestSupport
import Testing
import Waypoint

// The Lab's mixed demos: one router keeps the path of a UIKit stack, and an older screen gets the
// result of the checkout it starts.
struct MixedDemoTests {
    private static let hostFlow = FlowID("host")

    @Test("A back the reader makes in the UIKit stack takes the product off the path")
    func backTakesTheProductOff() throws {
        let demo = makeStack()
        let product = try #require(demo.products.first)
        demo.showProduct(product)
        let shown = try #require(demo.router.state.path.first)
        #expect(demo.product(for: shown) == product)

        demo.keepScreens(0)

        #expect(demo.router.state.path.isEmpty)
    }

    @Test("Showing the screens the UIKit stack already shows changes nothing")
    func sameScreensChangeNothing() throws {
        let demo = makeStack()
        let product = try #require(demo.products.first)
        demo.showProduct(product)
        let path = demo.router.state.path

        demo.keepScreens(path.count)

        #expect(demo.router.state.path == path)
    }

    @Test("Placing the order gives the older screen its number")
    func placingTheOrderGivesItsNumber() {
        let host = StackRouter(flow: Self.hostFlow, configuration: NavigationConfiguration())
        let checkout = HostedCheckoutCoordinator()
        let results = ResultLog<Int>()
        host.present(checkout, style: .fullScreenCover, onFinish: results.record)
        checkout.showReview()
        let expected: [FlowResult<Int>] = [
            .finished(1042)
        ]

        checkout.placeOrder()

        #expect(results.values == expected)
        #expect(host.presented == nil)
    }

    @Test("Closing the checkout gives the older screen no order")
    func closingGivesNoOrder() {
        let host = StackRouter(flow: Self.hostFlow, configuration: NavigationConfiguration())
        let checkout = HostedCheckoutCoordinator()
        let results = ResultLog<Int>()
        host.present(checkout, style: .fullScreenCover, onFinish: results.record)
        let expected: [FlowResult<Int>] = [
            .cancelled
        ]

        checkout.cancel()

        #expect(results.values == expected)
        #expect(host.presented == nil)
    }

    @Test("A swipe down closes what the popover demo presents")
    func swipeClosesThePopover() {
        let demo = PresentedDetailsCoordinator(content: .popover, navigation: NavigationConfiguration())
        demo.present()
        #expect(demo.isShowing)

        demo.sync(false)

        #expect(!demo.isShowing)
    }

    private func makeStack() -> UIKitStackCoordinator {
        UIKitStackCoordinator(catalog: SampleCatalog(), navigation: NavigationConfiguration())
    }
}
