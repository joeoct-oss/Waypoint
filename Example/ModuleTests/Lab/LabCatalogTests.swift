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
    // The link and guard demos run in the shop, which the main tabs' tests cover.
    @Test("A demo runs over the Lab exactly when it is ready and isn't the shop's own", arguments: LabExample.allCases)
    func demoRunsExactlyWhenReady(example: LabExample) {
        let demos = TestLab.makeFactory().makeDemos()

        demos.run(example)

        let runsOverTheLab = example.isReady(in: .swiftUI) && !example.runsInTheShop
        #expect((demos.presentedDemo != nil) == runsOverTheLab)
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
