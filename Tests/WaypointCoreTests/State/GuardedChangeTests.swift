//
//  GuardedChangeTests.swift
//  Waypoint
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import Foundation
import Testing
import Understudy
import WaypointTestSupport

@testable import WaypointCore

/// Values change only through functions that guard the change ("`let` by default" in CONTRIBUTING).
@Suite("Guarded changes")
@MainActor
struct GuardedChangeTests {
    @Test("Sheet options are always valid")
    func sheetOptionsAreAlwaysValid() {
        let noDetents: [SheetDetent] = []
        let large: [SheetDetent] = [.large]

        let options = SheetOptions(detents: noDetents, selectedDetent: .medium, fitsContentLimit: .fitsContent)

        #expect(options.detents == large)
        #expect(options.selectedDetent == nil)
        #expect(options.fitsContentLimit == .large)
    }

    @Test("Sheet options change through with functions")
    func sheetOptionsChangeThroughWithFunctions() {
        let base = SheetOptions.default
        let mediumAndLarge: [SheetDetent] = [.medium, .large]
        let large: [SheetDetent] = [.large]
        let changed =
            base
            .withDetents(mediumAndLarge, selected: .medium)
            .withFitsContentLimit(.medium)
            .withDragIndicator(true)
            .withInteractiveDismiss(false)

        #expect(base == .default)
        #expect(changed.detents == mediumAndLarge)
        #expect(changed.selectedDetent == .medium)
        #expect(changed.fitsContentLimit == .medium)
        #expect(changed.showsDragIndicator == true)
        #expect(!changed.allowsInteractiveDismiss)
        #expect(changed.withDetents(large).selectedDetent == nil)
    }

    @Test("Decoded sheet options are checked")
    func decodedSheetOptionsAreChecked() throws {
        let json = Data(#"{"detents":[],"fitsContentLimit":{"fitsContent":{}},"allowsInteractiveDismiss":true}"#.utf8)

        let options = try JSONDecoder().decode(SheetOptions.self, from: json)

        #expect(options == SheetOptions())
    }

    @Test("Tab state always keeps its selection among its tabs")
    func tabStateKeepsSelectionInTabs() throws {
        let missing = TabState(tabs: MainTab.homeAndShop, selection: .profile)
        let noTabs: [MainTab] = []
        let shopOnly: [MainTab] = [.shop]
        let empty = TabState(tabs: noTabs, selection: MainTab.shop)
        let json = Data(#"{"tabs":["home","shop"],"selection":"profile"}"#.utf8)

        #expect(missing.selection == .home)
        #expect(empty.tabs == shopOnly)
        #expect(try JSONDecoder().decode(TabState<MainTab>.self, from: json).selection == .home)
    }

    @Test("The log configuration changes through with functions")
    func logConfigurationChangesThroughWithFunctions() {
        let base = LogConfiguration.default
        let issuesOnly: Set<LogCategory> = [.issues]
        let changed =
            base
            .withMinimumLevel(.debug)
            .withCategories(issuesOnly)
            .withPrivateValuesRevealed(true)

        #expect(base.minimumLevel == .notice)
        #expect(changed.minimumLevel == .debug)
        #expect(changed.categories == issuesOnly)
        #expect(changed.revealsPrivateValues)
    }

    @Test("A fallback policy sets and clears a fallback")
    func fallbackPolicySetsAndClears() {
        let policy = FallbackPolicy().withFallback(.popToRoot, for: .emptyPath)

        #expect(policy[.emptyPath] == .popToRoot)
        #expect(policy.withFallback(nil, for: .emptyPath)[.emptyPath] == nil)
        #expect(FallbackPolicy()[.emptyPath] == nil)
    }

    @Test("Registering leaves the original registry unchanged")
    func registeringLeavesTheOriginalRegistryUnchanged() {
        let empty = RouteRegistry()
        let registry = empty.registering(HomeRoute.self)

        #expect(!empty.isRegistered(HomeRoute.self))
        #expect(registry.isRegistered(HomeRoute.self))
    }

    @Test("A queue limit below one is refused and logged as a fault")
    func queueLimitBelowOneIsRefused() throws {
        let handler = LogHandlerSpy(isEnabled: true)
        let logging = LogConfiguration(handler: handler, format: .structured)
        let configuration = NavigationConfiguration(logging: logging, maxQueuedChanges: 0)

        let line: UInt = #line + 1
        let router = StackRouter(configuration: configuration)

        #expect(router.configuration.maxQueuedChanges == 32)
        let message = try #require(handler.messages.first)
        #expect(handler.messages.count == 1)
        #expect(message.level == .fault)
        #expect(message.text.hasPrefix("invalidSetting flow=main"))
        #expect(message.line == line)
    }

    @Test("A push fallback applies only to a route not in the path")
    func pushFallbackOnlySetsForRouteNotInPath() {
        let router = StackRouter(configuration: .permissive)
        let reported = Spy<NavigationIssue.Kind, Void>()
        router.tree.onReported { issue in
            reported(issue.kind)
        }

        router.setFallback(.push, for: .emptyPath)
        router.setFallback(.push, for: .routeNotInPath)

        #expect(router.fallbackPolicy[.emptyPath] == nil)
        #expect(router.fallbackPolicy[.routeNotInPath] == .push)
        let expectedKinds: [NavigationIssue.Kind] = [.invalidSetting]
        #expect(reported.calls == expectedKinds)
    }
}
