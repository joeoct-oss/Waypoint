//
//  LinkInbox.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import ExampleNavigation
import ExampleServices
import ExampleStore
import Foundation
import Observation

// Takes every link and notification a window gets, and decides what it does: open at once, wait
// for sign in, wait until a screen the router didn't present closes, or change nothing and say why.
// A link that waits for sign in is kept in the local store for a day, so it survives the app
// closing; Cancel drops it. The main tabs (`LinkDestination`) do the opening, in one transaction.
//
// Stand-in for Waypoint: the deep link inbox, the login guard and the feature guard. To port,
// delete this folder and hand the app's links to Waypoint's own inbox, with the guards on it.
//
// Conformances:
// - `Observable` (from `@Observable`), so the link tester and the tabs redraw when a link arrives.
// - `LinkReceiving`, so a feature can send it a link without naming this type.
@Observable
final class LinkInbox: LinkReceiving {
    private let services: LinkInboxServices
    private let toaster: Toaster
    // `var` because each link replaces it.
    private(set) var report: LinkReport?
    // `var` because the link tester's picker sets it.
    private(set) var screenPolicy: ScreenPolicy
    // `var` because a link sets it when it has to wait for a screen, and `openWaiting()` takes it.
    private var waitingDelivery: LinkDelivery?
    // `var` because the main tabs connect once they exist. Weak, since they own the inbox.
    @ObservationIgnored private weak var destination: (any LinkDestination)?

    var waiting: AppLink? {
        waitingDelivery?.link
    }

    init(
        services: LinkInboxServices,
        toaster: Toaster
    ) {
        self.services = services
        self.toaster = toaster
        report = nil
        screenPolicy = .wait
        waitingDelivery = nil
        destination = nil
    }

    func connect(to destination: any LinkDestination) {
        self.destination = destination
    }

    // Opens the link the app was launched with, or the one that still waited for sign in when the
    // app closed, unless that was over a day ago.
    func start(with url: URL?) {
        if let url {
            receive(url)
            return
        }
        guard let held = services.store.heldLink else {
            return
        }
        services.store.heldLink = nil
        guard held.isFresh(at: Date()) else {
            return
        }
        receive(held.url)
    }

    func setScreenPolicy(_ policy: ScreenPolicy) {
        screenPolicy = policy
    }

    func receive(_ url: URL) {
        receive(url, isTyped: false)
    }

    func receive(typed text: String) {
        guard let url = URL(string: text) else {
            refuseUnknown(text, isTyped: true)
            return
        }
        receive(url, isTyped: true)
    }

    func receive(notification json: String) {
        guard let payload = OrderPayload.decode(json), let url = LinkPattern.order.url(id: payload.orderID) else {
            let report = LinkReport(
                isRefused: true,
                title: "Bad notification",
                detail: "The payload has no order number. Stayed where you were."
            )
            refuse(report, isTyped: true)
            return
        }
        let delivery = LinkDelivery(
            link: .order(payload.orderID),
            url: url,
            arrival: .notification,
            isTyped: false
        )
        take(delivery)
    }

    private func receive(
        _ url: URL,
        isTyped: Bool
    ) {
        switch LinkPattern.match(url) {
        case .link(let link):
            take(LinkDelivery(link: link, url: url, arrival: .link, isTyped: isTyped))
        case .noPattern:
            refuseUnknown(url.absoluteString, isTyped: isTyped)
        case .badNumber:
            refuseBadNumber(url, isTyped: isTyped)
        }
    }

    // Opens the link, or holds it for a screen the router didn't present, then for sign in.
    private func take(_ delivery: LinkDelivery) {
        guard !delivery.link.isTurnedOff else {
            refuseTurnedOff(delivery)
            return
        }
        guard let destination else {
            return
        }
        guard !destination.isCovered else {
            waitForScreen(delivery, in: destination)
            return
        }
        guard let reason = delivery.link.signInReason, !services.session.isSignedIn else {
            open(delivery)
            return
        }
        hold(delivery, for: reason, in: destination)
    }

    // A newer link takes the place of one that still waits.
    private func waitForScreen(
        _ delivery: LinkDelivery,
        in destination: any LinkDestination
    ) {
        waitingDelivery = delivery.arriving(.closedScreen)
        services.events.note("hold link \(delivery.url) until the screen over the app closes")
        if screenPolicy == .dismissFirst {
            destination.uncover()
        }
        destination.whenUncovered { [weak self] in
            self?.openWaiting()
        }
    }

    private func openWaiting() {
        guard let delivery = waitingDelivery else {
            return
        }
        waitingDelivery = nil
        take(delivery)
    }

    private func hold(
        _ delivery: LinkDelivery,
        for reason: SignInReason,
        in destination: any LinkDestination
    ) {
        services.store.heldLink = HeldLink(
            url: delivery.url,
            heldAt: Date()
        )
        services.events.note("redirect link \(delivery.url) to sign in")
        destination.signIn(
            for: reason,
            then: { [weak self] in self?.openHeld(delivery) },
            onCancel: { [weak self] in self?.dropHeld() }
        )
    }

    private func openHeld(_ delivery: LinkDelivery) {
        services.store.heldLink = nil
        open(delivery.arriving(.signIn))
    }

    private func dropHeld() {
        services.store.heldLink = nil
        services.events.note("drop the link that waited for sign in")
    }

    private func open(_ delivery: LinkDelivery) {
        guard let target = target(of: delivery.link) else {
            refuseMissing(delivery)
            return
        }
        guard let change = destination?.open(target) else {
            return
        }
        let report = delivery.report(change: change)
        self.report = report
        services.events.note("open link \(delivery.url): \(change)")
        toaster.show(ToastContent(title: report.title, outcome: report.detail))
    }

    // What the link leads to, or `nil` when the shop has no such product or order.
    private func target(of link: AppLink) -> LinkTarget? {
        switch link {
        case .product(let id):
            return services.catalog.product(id: id).map { product in LinkTarget.product(product) }
        case .order(let id):
            return services.orders.order(id: id).map { order in LinkTarget.order(order) }
        case .cart:
            return .cart
        case .checkout:
            return .checkout
        case .reviews:
            return nil
        }
    }
}

extension LinkInbox {
    private func refuseUnknown(
        _ text: String,
        isTyped: Bool
    ) {
        let report = LinkReport(
            isRefused: true,
            title: "No route for this link",
            detail: "\(text) matched no pattern. Stayed where you were."
        )
        refuse(report, isTyped: isTyped)
    }

    private func refuseBadNumber(
        _ url: URL,
        isTyped: Bool
    ) {
        let report = LinkReport(
            isRefused: true,
            title: "Bad link",
            detail: "\(url): invalidParameter id, expected Int. Stayed where you were."
        )
        refuse(report, isTyped: isTyped)
    }

    private func refuseTurnedOff(_ delivery: LinkDelivery) {
        let report = LinkReport(
            isRefused: true,
            title: "Reviews are off in this build",
            detail: "FeatureGuard denied \(delivery.url). Nothing changed."
        )
        refuse(report, isTyped: delivery.isTyped)
    }

    private func refuseMissing(_ delivery: LinkDelivery) {
        let report = LinkReport(
            isRefused: true,
            title: "This link leads nowhere",
            detail: "The shop has no \(delivery.link.name). Stayed where you were."
        )
        refuse(report, isTyped: delivery.isTyped)
    }

    // Keeps the report for the link tester and the event log, and shows it unless the tester does.
    private func refuse(
        _ report: LinkReport,
        isTyped: Bool
    ) {
        self.report = report
        services.events.note("\(report.title): \(report.detail)", outcome: .failed)
        guard !isTyped else {
            return
        }
        toaster.show(ToastContent(title: report.title, outcome: report.detail, tone: .warning))
    }
}

// What the inbox reads and writes: who is signed in, the link it holds, the shop's products and
// orders, and the event log.
struct LinkInboxServices {
    let session: Session
    let store: LocalStore
    let orders: OrderBook
    let catalog: any ProductCatalog
    let events: EventLog
}
