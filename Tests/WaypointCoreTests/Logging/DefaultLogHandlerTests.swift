//
//  DefaultLogHandlerTests.swift
//  Waypoint
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import Testing
import WaypointTestSupport

@testable import WaypointCore

/// What the renderers add to logging: the default handler they may replace, the
/// `push` interval and the held-change line. The unified log handler itself is tested on the Mac,
/// in `WaypointOSLogTests`.
@Suite("Default log handler")
@MainActor
struct DefaultLogHandlerTests {
    /// A root router whose tree logs with `logging`, and a permissive registry.
    private static func router(_ logging: LogConfiguration) -> StackRouter {
        StackRouter(configuration: NavigationConfiguration(logging: logging, registry: .permissive))
    }

    @Test("A log configuration without a handler uses the default one")
    func configurationWithoutHandlerUsesTheDefault() {
        let handler = LogHandlerSpy(isEnabled: true)

        #expect(LogConfiguration.default.usesDefaultHandler)
        #expect(LogConfiguration(minimumLevel: .debug).usesDefaultHandler)
        #expect(LogConfiguration.default.withMinimumLevel(.debug).withFormat(.structured).usesDefaultHandler)
        #expect(!LogConfiguration.disabled.usesDefaultHandler)
        #expect(!LogConfiguration(handler: handler).usesDefaultHandler)
        #expect(!LogConfiguration.default.withHandler(handler).usesDefaultHandler)
        #expect(!LogConfiguration(handler: handler).withMinimumLevel(.debug).usesDefaultHandler)
    }

    @Test("Installing replaces the default handler once")
    func installReplacesTheDefaultHandlerOnce() {
        let installed = LogHandlerSpy(isEnabled: true)
        let later = LogHandlerSpy(isEnabled: true)
        let router = Self.router(LogConfiguration(minimumLevel: .debug, format: .structured))

        #expect(router.installDefaultLogHandler { installed })
        #expect(!router.installDefaultLogHandler { later })
        router.push(HomeRoute())

        #expect(router.configuration.logging.handler is LogHandlerSpy)
        #expect(router.configuration.logging.minimumLevel == .debug)
        #expect(installed.routerTexts == ["pushed [HomeRoute] flow=main"])
        #expect(later.messages.isEmpty)
    }

    @Test("Installing keeps the app's own handler")
    func installKeepsTheAppsHandler() {
        let apps = LogHandlerSpy(isEnabled: true)
        let installed = LogHandlerSpy(isEnabled: true)
        let router = Self.router(LogConfiguration(handler: apps, minimumLevel: .debug, format: .structured))

        #expect(!router.installDefaultLogHandler { installed })
        router.push(HomeRoute())

        #expect(apps.routerTexts == ["pushed [HomeRoute] flow=main"])
        #expect(installed.messages.isEmpty)
    }

    @Test("Installing keeps disabled logging off")
    func installKeepsLoggingDisabled() {
        let installed = LogHandlerSpy(isEnabled: true)
        let router = Self.router(.disabled)

        #expect(!router.installDefaultLogHandler { installed })
        router.push(HomeRoute())

        #expect(router.configuration.logging.handler is DisabledLogHandler)
        #expect(!installed.isEnabledSpy.wasCalled)
    }

    @Test("Installing on a child covers the whole tree")
    func installOnAChildCoversTheWholeTree() throws {
        let installed = LogHandlerSpy(isEnabled: true)
        let root = Self.router(LogConfiguration(minimumLevel: .debug, format: .structured))
        root.present(SettingsRoute())
        let child = try #require(root.presented)

        #expect(child.installDefaultLogHandler { installed })
        installed.resetCalls()
        root.push(HomeRoute())

        #expect(installed.routerTexts == ["pushed [HomeRoute] flow=main"])
    }

    @Test("Installing on a tab container covers the whole tree")
    func installOnATabContainerCoversTheWholeTree() {
        let installed = LogHandlerSpy(isEnabled: true)
        let logging = LogConfiguration(minimumLevel: .debug, format: .structured)
        let configuration = NavigationConfiguration(logging: logging)
        let tabs = TabRouter(tabs: MainTab.homeAndShop, selection: .home, configuration: configuration)

        #expect(tabs.installDefaultLogHandler { installed })

        #expect(tabs.configuration.logging.handler is LogHandlerSpy)
    }

    @Test("A push is measured as a renderer interval")
    func pushIsMeasuredAsARendererInterval() {
        let handler = LogHandlerSpy(isEnabled: true)
        let router = Self.router(LogConfiguration(handler: handler, minimumLevel: .debug))
        let route = AnyRoute(ProductRoute(id: 1))
        handler.resetCalls()
        let order = handler.intervalOrder()

        router.rendererDidStartPush(of: route)
        router.rendererDidEndPush(of: route)

        let push = LogInterval(name: "push", category: .renderer, id: 1)
        let expectedIntervals = [push]
        let expectedOrder = ["began", "ended"]
        #expect(handler.beginIntervalSpy.calls == expectedIntervals)
        #expect(handler.endIntervalSpy.calls == expectedIntervals)
        #expect(order.names == expectedOrder)
    }

    @Test("A replaced push's interval ends before the new one begins")
    func replacedPushEndsBeforeTheNewOneBegins() {
        let handler = LogHandlerSpy(isEnabled: true)
        let router = Self.router(LogConfiguration(handler: handler, minimumLevel: .debug))
        let first = AnyRoute(ProductRoute(id: 1))
        let second = AnyRoute(ProductRoute(id: 2))
        let order = handler.intervalOrder()

        router.rendererDidStartPush(of: first)
        router.rendererDidStartPush(of: second)
        router.rendererDidEndPush(of: first)
        router.rendererDidEndPush(of: second)

        let firstPush = LogInterval(name: "push", category: .renderer, id: 1)
        let secondPush = LogInterval(name: "push", category: .renderer, id: 2)
        let expectedIntervals = [firstPush, secondPush]
        let expectedOrder = ["began", "ended", "began", "ended"]
        #expect(handler.beginIntervalSpy.calls == expectedIntervals)
        #expect(handler.endIntervalSpy.calls == expectedIntervals)
        #expect(order.names == expectedOrder)
    }

    @Test("A push is not measured when the renderer category is off")
    func pushIsNotMeasuredWhenRendererIsOff() {
        let handler = LogHandlerSpy(isEnabled: true)
        let navigationOnly: Set<LogCategory> = [.navigation]
        let logging = LogConfiguration(handler: handler, minimumLevel: .debug, categories: navigationOnly)
        let router = Self.router(logging)
        let route = AnyRoute(ProductRoute(id: 1))

        router.rendererDidStartPush(of: route)
        router.rendererDidEndPush(of: route)

        #expect(handler.measuredNothing)
    }

    @Test("A held change is logged at debug in the renderer category")
    func heldChangeIsLoggedAtDebugInRenderer() {
        let handler = LogHandlerSpy(isEnabled: true)
        let structured = Self.router(LogConfiguration(handler: handler, minimumLevel: .debug, format: .structured))
        let readable = Self.router(LogConfiguration(handler: handler, minimumLevel: .debug))

        structured.rendererDidHoldChange(for: .milliseconds(450))
        readable.rendererDidHoldChange(for: .milliseconds(450))

        #expect(handler.routerMessages.map(\.level) == [.debug, .debug])
        #expect(handler.routerMessages.map(\.category) == [.renderer, .renderer])
        #expect(handler.routerTexts[0] == "heldChange flow=main wait=450ms")
        #expect(handler.routerTexts[1] == "Waypoint  main       hold     waits 450 ms for the running transition")
    }

    @Test("A held change is not logged at notice")
    func heldChangeIsQuietAtNotice() {
        let handler = LogHandlerSpy(isEnabled: true)
        let router = Self.router(LogConfiguration(handler: handler))

        router.rendererDidHoldChange(for: .milliseconds(450))

        #expect(handler.routerMessages.isEmpty)
    }
}
