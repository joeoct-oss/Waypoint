//
//  LabCatalogTests.swift
//  ExampleLabTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleLab
import Testing

// The Navigation Lab's catalog: every capability has demos, each either runs or is listed as Soon.
struct LabCatalogTests {
    @Test("A demo runs exactly when the Lab lists it as ready", arguments: LabExample.allCases)
    func demoRunsExactlyWhenReady(example: LabExample) {
        let demos = TestLab.makeFactory().makeDemos()

        demos.run(example)

        #expect((demos.presentedDemo != nil) == example.isReady(in: .swiftUI))
    }

    @Test("Every capability has a demo", arguments: LabCapability.allCases)
    func everyCapabilityHasADemo(capability: LabCapability) {
        #expect(!capability.examples.isEmpty)
    }

    @Test("A demo that closed is the finished one")
    func closedDemoIsTheFinishedOne() {
        let demos = TestLab.makeFactory().makeDemos()
        demos.run(.changeTabs)
        #expect(demos.finishedRun == nil)

        demos.dismissDemo()
        demos.releaseDemo()

        #expect(demos.finishedRun?.example == .changeTabs)
    }
}
