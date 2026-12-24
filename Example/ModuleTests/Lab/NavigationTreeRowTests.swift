//
//  NavigationTreeRowTests.swift
//  ExampleLabTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleLab
import Testing

// The navigation tree as the Lab draws it, read from the text the routers print.
struct NavigationTreeRowTests {
    private static let tree = """
        tabs             home · [shop] · profile
        └ stack          Shop › Product (…)
          └ sheet filter Filter › Price
        """

    @Test("Each router is a row under the one that holds it, with its screens in order")
    func routersAreRowsWithTheirScreens() throws {
        let rows = NavigationTreeRow.rows(in: Self.tree)

        let names = [
            "tabs",
            "stack",
            "sheet filter",
        ]
        let depths = [
            0,
            1,
            2,
        ]
        let screens = [
            "Shop",
            "Product (…)",
        ]
        #expect(rows.map(\.name) == names)
        #expect(rows.map(\.depth) == depths)
        #expect(rows[1].steps == screens)
    }

    @Test("Only the presented flow is marked as presented, and the reader is on the top one")
    func presentedFlowIsCurrent() {
        let rows = NavigationTreeRow.rows(in: Self.tree)

        let marks = [
            false,
            false,
            true,
        ]
        #expect(rows.map(\.isPresented) == marks)
        #expect(rows.map(\.isCurrent) == marks)
    }

    @Test("An empty tree has no rows")
    func emptyTreeHasNoRows() {
        #expect(NavigationTreeRow.rows(in: "").isEmpty)
    }
}
