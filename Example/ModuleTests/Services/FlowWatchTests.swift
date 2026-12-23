//
//  FlowWatchTests.swift
//  ExampleServicesTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleServices
import Testing

// The leak check on closed flows: one that went away ticks, and one something still holds is named.
struct FlowWatchTests {
    @Test("A closed flow that nothing holds is released")
    func closedFlowIsReleased() throws {
        let flowWatch = FlowWatch()

        flowWatch.watch(Flow(), named: "Checkout")
        flowWatch.checkNow()

        let checkout = try #require(flowWatch.flows.first)
        #expect(checkout.name == "Checkout")
        #expect(checkout.state == .released)
    }

    @Test("A closed flow that something still holds is alive until it lets go")
    func keptFlowIsAlive() throws {
        let flowWatch = FlowWatch()

        flowWatch.keepSample()
        flowWatch.checkNow()

        let kept = try #require(flowWatch.flows.first)
        #expect(kept.state == .alive)
        #expect(kept.holder != nil)

        flowWatch.releaseSample()

        #expect(flowWatch.flows.first?.state == .released)
    }

    @Test("Letting go of a flow watches it by its type's name")
    func releasedFlowIsNamedByItsType() {
        let flowWatch = FlowWatch()

        let kept = flowWatch.release(Flow())

        #expect(kept == nil)
        #expect(flowWatch.flows.first?.name == "Flow")
    }
}

// A flow a test closes.
private final class Flow { }
