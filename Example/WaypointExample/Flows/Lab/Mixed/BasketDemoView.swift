//
//  BasketDemoView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleStore
import SwiftUI
import UIKit
import Waypoint

// The older UIKit basket as the Lab shows it, in a plain UIKit stack.
//
// Conformances:
// - `UIViewControllerRepresentable`, so SwiftUI's cover shows it.
struct BasketDemoView: UIViewControllerRepresentable {
    let products: [Product]
    let starter: HostedFlowStarter
    let onClose: () -> Void

    func makeUIViewController(context: Context) -> UINavigationController {
        let basket = BasketController(products: products, starter: starter, onClose: onClose)
        return UINavigationController(rootViewController: basket)
    }

    func updateUIViewController(
        _ controller: UINavigationController,
        context: Context
    ) { }
}

// An older UIKit screen (MX-03) that owns no router: it lists what is in the basket, starts the
// checkout and says what came back.
final class BasketController: UITableViewController {
    private static let cellID = "line"

    private let products: [Product]
    private let starter: HostedFlowStarter
    private let onClose: () -> Void
    // `var` because each checkout replaces it.
    private var result: String?

    init(
        products: [Product],
        starter: HostedFlowStarter,
        onClose: @escaping () -> Void
    ) {
        self.products = products
        self.starter = starter
        self.onClose = onClose
        result = nil
        super.init(style: .insetGrouped)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("The basket is made in code, never from a storyboard.")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Basket"
        tableView.accessibilityIdentifier = Identifiers.basket
        tableView.backgroundColor = UIColor(Palette.background.color)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: Self.cellID)
        let close = UIAction { [weak self] _ in
            self?.onClose()
        }
        navigationItem.leftBarButtonItem = UIBarButtonItem(systemItem: .close, primaryAction: close)
        navigationItem.leftBarButtonItem?.accessibilityIdentifier = Identifiers.labDemoClose
        let checkOut = UIAction(title: "Check out") { [weak self] _ in
            self?.checkOut()
        }
        navigationItem.rightBarButtonItem = UIBarButtonItem(primaryAction: checkOut)
        navigationItem.rightBarButtonItem?.accessibilityIdentifier = Identifiers.basketCheckout
    }

    override func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        products.count + (result == nil ? 0 : 1)
    }

    override func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: Self.cellID, for: indexPath)
        // `var` because a content configuration is a value UIKit asks to fill in.
        var content = UIListContentConfiguration.subtitleCell()
        if indexPath.row < products.count {
            content.text = products[indexPath.row].name
            content.secondaryText = products[indexPath.row].category
        } else {
            content.text = result
            cell.accessibilityIdentifier = Identifiers.basketResult
        }
        cell.contentConfiguration = content
        cell.selectionStyle = .none
        return cell
    }

    private func checkOut() {
        starter.startCheckout(from: self) { [weak self] result in
            self?.show(result)
        }
    }

    private func show(_ result: FlowResult<Int>) {
        self.result = result.basketLine
        tableView.reloadData()
    }
}

extension FlowResult<Int> {
    // What the basket says about a checkout that ended this way.
    fileprivate var basketLine: String {
        switch self {
        case .finished(let number):
            return "Order \(number) placed"
        case .cancelled:
            return "Checkout was cancelled"
        }
    }
}
