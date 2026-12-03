//
//  LogHandlerSpy.swift
//  Waypoint
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import Understudy
import WaypointCore

/// A log handler for tests, written by Understudy: each requirement records its calls on a spy
/// (`logSpy`, `isEnabledSpy`, `beginIntervalSpy`, `endIntervalSpy`) and answers as the test
/// scripts it. `LogHandlerSpy(isEnabled: true)` accepts every message, and
/// `LogHandlerSpy(isEnabled: false)` none.
///
/// Conformances:
/// - `LogHandler`, so a configuration can log to it.
@GenerateSpies
package final class LogHandlerSpy: LogHandler {
    /// Answers whether the handler accepts the message.
    @Spied
    package func isEnabled(level: LogLevel, category: LogCategory) -> Bool

    /// Records the message.
    @Spied
    package func log(_ message: LogMessage)

    /// Records the start of an interval.
    @Spied
    package func beginInterval(_ interval: LogInterval)

    /// Records the end of an interval.
    @Spied
    package func endInterval(_ interval: LogInterval)
}

extension LogHandlerSpy {
    /// How the journey's lines start, in the readable format with and without symbols and in the
    /// structured format.
    private static let journeyStarts = [
        "🧭 ",
        "⚠️ ",
        "┌─ 🧭",
        "+- Waypoint",
        "Waypoint screen_viewed",
        "Waypoint tab_selected",
        "Waypoint flow_",
        "Waypoint duplicate",
        "screen_viewed ",
        "tab_selected ",
        "flow_started ",
        "flow_finished ",
        "flow_cancelled ",
        "duplicate_screen ",
    ]

    /// The messages so far.
    package var messages: [LogMessage] {
        logSpy.calls
    }

    /// The text of each message so far.
    package var texts: [String] {
        messages.map(\.text)
    }

    /// The messages so far that the routers write about their own mechanics and issues, without
    /// the journey's lines and boxes.
    package var routerMessages: [LogMessage] {
        messages.filter { message in
            !Self.isJourney(message.text)
        }
    }

    /// The text of each router message so far, without the journey's.
    package var routerTexts: [String] {
        routerMessages.map(\.text)
    }

    /// The text of each journey message so far: a box per change in the readable format, a line
    /// per entry in the structured format.
    package var journeyTexts: [String] {
        texts.filter(Self.isJourney)
    }

    /// The journey's boxes so far.
    package var journeyBoxes: [String] {
        texts.filter(Self.isJourneyBox)
    }

    /// Whether no interval began or ended so far.
    package var measuredNothing: Bool {
        !beginIntervalSpy.wasCalled && !endIntervalSpy.wasCalled
    }

    /// Whether a message is one of the journey's lines or boxes.
    private static func isJourney(_ text: String) -> Bool {
        journeyStarts.contains { start in
            text.hasPrefix(start)
        }
    }

    /// Whether a message is a journey box.
    private static func isJourneyBox(_ text: String) -> Bool {
        text.hasPrefix("┌─ 🧭") || text.hasPrefix("+- Waypoint")
    }

    /// The order of the intervals' starts and ends from now on, as `began` and `ended`.
    package func intervalOrder() -> CallOrder {
        CallOrder {
            Watched(beginIntervalSpy, as: "began")
            Watched(endIntervalSpy, as: "ended")
        }
    }

    /// Forgets every call so far and keeps the scripted answers, so a test can set up a tree first
    /// and then check only what its own calls logged.
    package func resetCalls() {
        isEnabledSpy.reset()
        logSpy.reset()
        beginIntervalSpy.reset()
        endIntervalSpy.reset()
    }
}
