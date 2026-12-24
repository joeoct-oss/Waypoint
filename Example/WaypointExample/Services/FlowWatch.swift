//
//  FlowWatch.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import Foundation
import Observation

// Watches closed flows go away (DB-05). A feature hands over a flow's coordinator or draft as it
// lets go of it, and two seconds later the watch looks whether it was released. One still alive is
// a leak, often a closure that captures `self`. It holds them weakly, so watching keeps nothing
// alive. Debug builds only: a release build watches nothing.
//
// Stand-in for Waypoint: the leak check on closed routers and coordinators. To port, delete this
// and read what Waypoint reports.
//
// Conformances:
// - `Observable` (from `@Observable`), so the Lab's screen follows each check.
@Observable
package final class FlowWatch {
    private static let checkDelay = Duration.seconds(2)
    private static let capacity = 50

    // `var` because each closed flow joins it and each check updates it.
    package private(set) var flows: [WatchedFlow]
    // `var` because the Lab's sample leak is kept here until the reader releases it.
    private var sample: KeptFlow?

    package var isKeepingSample: Bool {
        sample != nil
    }

    package init() {
        flows = []
        sample = nil
    }

    // Watches `flow` once its owner lets it go, by its type's name unless `name` says otherwise.
    // `holder` names what keeps it, when that is known.
    package func watch(
        _ flow: AnyObject?,
        named name: String? = nil,
        holder: String? = nil
    ) {
        #if DEBUG
            guard let flow else {
                return
            }
            let watched = WatchedFlow(
                name: name ?? String(describing: type(of: flow)),
                holder: holder,
                closed: Date(),
                flow: flow
            )
            flows = Array(([watched] + flows).prefix(Self.capacity))
            Task {
                try? await Task.sleep(for: Self.checkDelay)
                checkNow()
            }
        #endif
    }

    // Watches `flow` and returns `nil`, which its owner keeps in its place:
    // `checkout = flowWatch.release(checkout)`.
    //
    // Conformances:
    // - `Flow: AnyObject`, since only an object can leak.
    package func release<Flow: AnyObject>(_ flow: Flow?) -> Flow? {
        watch(flow)
        return nil
    }

    // Looks at every closed flow again.
    package func checkNow() {
        flows = flows.map { flow in flow.checked() }
    }

    // Closes a sample flow that a closure of its own keeps alive, so the reader sees what a leak
    // looks like.
    package func keepSample() {
        let kept = KeptFlow()
        sample = kept
        watch(
            kept,
            named: "SampleFlow",
            holder: "SampleFlow.onFinish (closure)"
        )
    }

    package func releaseSample() {
        sample = nil
        checkNow()
    }
}

// One closed flow, and whether it has gone.
//
// Conformances:
// - `Identifiable`, so a list tells two runs of the same flow apart.
package struct WatchedFlow: Identifiable {
    // Whether a closed flow was released, still lives, or hasn't been looked at yet.
    package enum WatchState {
        case checking
        case released
        case alive
    }

    package let id: UUID
    package let name: String
    package let holder: String?
    package let closed: Date
    package let state: WatchState
    // Weak, so watching a flow doesn't keep it. `var` because Swift clears it when the flow goes.
    private weak var flow: AnyObject?

    fileprivate init(
        name: String,
        holder: String?,
        closed: Date,
        flow: AnyObject
    ) {
        id = UUID()
        self.name = name
        self.holder = holder
        self.closed = closed
        state = .checking
        self.flow = flow
    }

    private init(checking watched: WatchedFlow) {
        id = watched.id
        name = watched.name
        holder = watched.holder
        closed = watched.closed
        state = watched.flow == nil ? .released : .alive
        flow = watched.flow
    }

    fileprivate func checked() -> WatchedFlow {
        WatchedFlow(checking: self)
    }
}

// The sample leak's flow, which the watch keeps in place of a closure.
private final class KeptFlow { }
