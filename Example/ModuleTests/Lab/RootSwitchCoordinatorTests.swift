//
//  RootSwitchCoordinatorTests.swift
//  ExampleLabTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleLab
import Testing
import Waypoint

// The root switch demo: a login that turns into tabs and back, with nothing left open.
struct RootSwitchCoordinatorTests {
    @Test("Signing in shows new tabs on Shop")
    func signingInShowsTabsOnShop() throws {
        let demo = makeDemo(start: .signIn)
        #expect(demo.root == .login)

        demo.finishSignIn(password: "orbit")

        let tabs = try #require(demo.tabs)
        #expect(demo.root == .tabs)
        #expect(tabs.router.selection == .shop)
    }

    @Test("A wrong password stays on the login and says so")
    func wrongPasswordStaysOnTheLogin() {
        let demo = makeDemo(start: .signIn)

        demo.finishSignIn(password: "wrong")

        #expect(demo.root == .login)
        #expect(demo.errorMessage != nil)
    }

    @Test("A session that ends with a sheet open closes the sheet and shows the login")
    func endedSessionClosesTheSheet() throws {
        let demo = makeDemo(start: .expiredSession)
        demo.showDetails()
        #expect(demo.isShowingSheet)
        let shop = try #require(demo.tabs).shop

        demo.expireSession()
        demo.signInAgain()

        #expect(shop.presented == nil)
        #expect(!demo.isShowingSheet)
        #expect(demo.root == .login)
        #expect(demo.loginTitle == "Sign in again")
    }

    @Test("What's new is queued during the change and shows after it")
    func whatsNewIsQueuedThenShows() {
        let demo = makeDemo(start: .queuedCall)

        demo.finishSignIn(password: "orbit")

        #expect(demo.queuedOutcome == NavigationOutcome.queued.description)
        #expect(demo.isShowingSheet)
    }

    private func makeDemo(start: RootSwitchStart) -> RootSwitchCoordinator {
        TestLab.makeFactory().makeRootSwitch(
            start: start,
            onClose: { }
        )
    }
}
