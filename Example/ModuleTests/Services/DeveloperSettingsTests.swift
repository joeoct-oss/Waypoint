//
//  DeveloperSettingsTests.swift
//  ExampleServicesTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleServices
import ExampleTestSupport
import Testing

// The Lab's developer settings: strict mode counts the calls a fallback recovered or that were
// ignored, and every setting outlives the launch.
struct DeveloperSettingsTests {
    @Test("With strict mode on, a call that didn't simply work counts as a failure", arguments: EventOutcome.allCases)
    func strictModeCountsCallsThatDidNotWork(outcome: EventOutcome) {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let settings = DeveloperSettings(store: store)
        let events = EventLog(onRecord: { entry in settings.check(entry) })
        settings.update { preferences in
            preferences.isStrict = true
        }

        events.note("routeNotInPath", outcome: outcome)

        let counts = outcome == .recovered || outcome == .ignored
        #expect(settings.strictFailureCount == (counts ? 1 : 0))
        #expect((settings.strictFailure?.text == "routeNotInPath") == counts)
    }

    @Test("With strict mode off, a recovered call is no failure")
    func recoveredCallIsFineByDefault() {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let settings = DeveloperSettings(store: store)
        let events = EventLog(onRecord: { entry in settings.check(entry) })

        events.note("routeNotInPath", outcome: .recovered)

        #expect(settings.strictFailure == nil)
    }

    @Test("A setting is the same after the next launch, until all data is cleared")
    func settingsOutliveTheLaunch() {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        DeveloperSettings(store: store).update { preferences in
            preferences.isStrict = true
            preferences.logLevel = .debug
        }

        let next = DeveloperSettings(store: store)
        #expect(next.preferences.isStrict)
        #expect(next.preferences.logLevel == .debug)

        store.clearAll()
        next.reload()
        #expect(!next.preferences.isStrict)
    }
}
