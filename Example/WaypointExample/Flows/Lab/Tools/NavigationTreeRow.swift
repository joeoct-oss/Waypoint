//
//  NavigationTreeRow.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import Foundation

// One router of the navigation tree, read from a line of `debugTree()`:
//
//     tabs             home · [shop] · profile
//     └ stack          Shop › Product (…)
//       └ sheet filter Filter
//
// Stand-in for Waypoint: the navigation tree as values. To port, delete `rows(in:)` and read the
// routers' own children.
//
// Conformances:
// - `Equatable`, so two rows can be compared.
package nonisolated struct NavigationTreeRow: Equatable {
    private static let branches = CharacterSet(charactersIn: "│├└ ")
    private static let branchWidth = 2
    private static let presentedPrefixes = [
        "sheet",
        "fullScreenCover",
    ]

    // How many routers are above it.
    package let depth: Int
    // The flow's name, after how it is presented, such as `sheet filter`.
    package let name: String
    // The screens it shows, first to last, or the tabs.
    package let steps: [String]
    // Whether the reader is here: the last router, which is the top of whatever is presented.
    package let isCurrent: Bool

    package var isPresented: Bool {
        Self.presentedPrefixes.contains { prefix in name.hasPrefix(prefix) }
    }

    package static func rows(in tree: String) -> [NavigationTreeRow] {
        let lines = tree.split(separator: "\n").map(String.init)
        guard let first = lines.first else {
            return []
        }
        let column = detailColumn(of: first)
        return lines.enumerated().map { index, line in
            row(
                for: line,
                detailColumn: column,
                isCurrent: index == lines.count - 1
            )
        }
    }

    // Every detail starts at one column. The first name has no spaces, so its detail is the first
    // text after one.
    private static func detailColumn(of line: String) -> Int {
        let name = line.prefix { character in character != " " }
        let gap = line.dropFirst(name.count).prefix { character in character == " " }
        return name.count + gap.count
    }

    private static func row(
        for line: String,
        detailColumn: Int,
        isCurrent: Bool
    ) -> NavigationTreeRow {
        let head = String(line.prefix(detailColumn))
        let name = head.trimmingCharacters(in: branches)
        let branch = head.prefix { character in "│├└ ".contains(character) }
        return NavigationTreeRow(
            depth: branch.count / branchWidth,
            name: name,
            steps: line.dropFirst(detailColumn).components(separatedBy: " › "),
            isCurrent: isCurrent
        )
    }
}
