//
//  SizeGuideView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import SwiftUI
import UIKit

// The size guide (MX-02), a UIKit table inside a SwiftUI sheet: three sizes, and Done, which it
// reports. The router presents the sheet like any other, so a drag down closes it the same way.
//
// Stand-in for Waypoint: UIKit screens in a SwiftUI stack. To port, delete `SizeGuideView` and
// give the route's destination the view controller.
//
// Conformances:
// - `UIViewControllerRepresentable`, so SwiftUI draws the UIKit screen.
package struct SizeGuideView: UIViewControllerRepresentable {
    package let onDone: () -> Void

    package init(onDone: @escaping () -> Void) {
        self.onDone = onDone
    }

    package func makeUIViewController(context: Context) -> UINavigationController {
        UINavigationController(rootViewController: SizeGuideController(onDone: onDone))
    }

    package func updateUIViewController(
        _ controller: UINavigationController,
        context: Context
    ) { }
}

private final class SizeGuideController: UITableViewController {
    private static let cellID = "size"
    private static let sizes = [
        ProductSize(name: "Small", width: "24 cm"),
        ProductSize(name: "Medium", width: "32 cm"),
        ProductSize(name: "Large", width: "40 cm"),
    ]

    private let onDone: () -> Void

    init(onDone: @escaping () -> Void) {
        self.onDone = onDone
        super.init(style: .insetGrouped)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("The size guide is made in code, never from a storyboard.")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Size guide"
        tableView.accessibilityIdentifier = Identifiers.sizeGuide
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: Self.cellID)
        let done = UIAction { [weak self] _ in
            self?.onDone()
        }
        navigationItem.rightBarButtonItem = UIBarButtonItem(systemItem: .done, primaryAction: done)
        navigationItem.rightBarButtonItem?.accessibilityIdentifier = Identifiers.sizeGuideDone
    }

    override func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        Self.sizes.count
    }

    override func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: Self.cellID, for: indexPath)
        let size = Self.sizes[indexPath.row]
        // `var` because a content configuration is a value UIKit asks to fill in.
        var content = UIListContentConfiguration.valueCell()
        content.text = size.name
        content.secondaryText = size.width
        cell.contentConfiguration = content
        cell.selectionStyle = .none
        return cell
    }
}

// One line of the size guide.
private struct ProductSize {
    let name: String
    let width: String
}
