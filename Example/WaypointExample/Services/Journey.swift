//
//  Journey.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import Foundation
import Observation

// What an analytics tool would get (AN-01, AN-02): each screen the reader saw, with the one before
// it and what brought it, and how often each flow started, finished and was cancelled.
// `JourneyHandler` fills it from the box the routers log for each change, so one change is one
// view, and route values never get here. Debug builds only: a release build logs no boxes.
//
// Stand-in for Waypoint: screen and flow events. To port, delete this file and `JourneyBoxReader`,
// and observe the events the routers report.
//
// Conformances:
// - `Observable` (from `@Observable`), so the Lab's Journey screen follows the reader.
@Observable
package final class Journey {
    private static let capacity = 200

    // `var` because each change adds a view at the front.
    package private(set) var views: [ScreenView]
    // `var` because each change counts the flows it started and ended.
    package private(set) var flows: [FlowCount]
    // `var` because a flow joins when it starts and leaves when it ends.
    private var openFlows: [StartedFlow]

    package init() {
        views = []
        flows = []
        openFlows = []
    }

    package func record(
        _ change: JourneyChange,
        at date: Date
    ) {
        if let screen = change.screen {
            show(screen, by: change.origin, at: date)
        }
        for ending in change.endedFlows {
            end(ending)
        }
        if let flow = change.startedFlow {
            openFlows.append(flow)
            count(flow.name) { counts in
                counts.started += 1
            }
        }
    }

    private func show(
        _ screen: String,
        by origin: String,
        at date: Date
    ) {
        let view = ScreenView(
            date: date,
            screen: screen,
            previous: views.first?.screen,
            origin: origin
        )
        views = Array(([view] + views).prefix(Self.capacity))
    }

    // The box names a flow that ended by its own name or by its coordinator's, so either finds the
    // start it belongs to.
    private func end(_ ending: FlowEnding) {
        let start = openFlows.lastIndex { flow in
            flow.name == ending.flow || flow.owner == ending.flow
        }
        let name = start.map { index in openFlows.remove(at: index).name } ?? ending.flow
        count(name) { counts in
            counts.finished += ending.isCancelled ? 0 : 1
            counts.cancelled += ending.isCancelled ? 1 : 0
        }
    }

    private func count(
        _ flow: String,
        _ change: (inout FlowCount) -> Void
    ) {
        let known = flows.firstIndex { counts in counts.name == flow }
        let index = known ?? flows.endIndex
        if known == nil {
            flows.append(FlowCount(name: flow))
        }
        change(&flows[index])
    }
}

// One screen the reader saw.
//
// Conformances:
// - `Identifiable`, so a list tells two views of the same screen apart.
package nonisolated struct ScreenView: Identifiable {
    package let id = UUID()
    package let date: Date
    // The screen's name, with no route values.
    package let screen: String
    // The screen before it, or `nil` for the first one.
    package let previous: String?
    // `user` for a tap on a system control or a swipe, `app` for a call the app made.
    package let origin: String
}

// How often one flow started and ended.
//
// Conformances:
// - `Identifiable`, so a list shows one row per flow.
package nonisolated struct FlowCount: Identifiable {
    package let name: String
    // `var` because each start adds one.
    package fileprivate(set) var started: Int
    // `var` because each finish adds one.
    package fileprivate(set) var finished: Int
    // `var` because each cancel adds one, a swipe down included.
    package fileprivate(set) var cancelled: Int

    package var id: String {
        name
    }

    fileprivate init(name: String) {
        self.name = name
        started = 0
        finished = 0
        cancelled = 0
    }
}
