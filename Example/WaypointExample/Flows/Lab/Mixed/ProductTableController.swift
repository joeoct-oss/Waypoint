//
//  ProductTableController.swift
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

// The UIKit list at the root of the UIKit stack demo. A row reports its product, and Close the end
// of the demo.
final class ProductTableController: UITableViewController {
    private static let cellID = "product"

    private let products: [Product]
    private let onSelect: (Product) -> Void
    private let onClose: () -> Void

    init(
        products: [Product],
        onSelect: @escaping (Product) -> Void,
        onClose: @escaping () -> Void
    ) {
        self.products = products
        self.onSelect = onSelect
        self.onClose = onClose
        super.init(style: .insetGrouped)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("The list is made in code, never from a storyboard.")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Shop"
        tableView.accessibilityIdentifier = Identifiers.uiKitList
        tableView.backgroundColor = UIColor(Palette.background.color)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: Self.cellID)
        let close = UIAction { [weak self] _ in
            self?.onClose()
        }
        navigationItem.leftBarButtonItem = UIBarButtonItem(systemItem: .close, primaryAction: close)
        navigationItem.leftBarButtonItem?.accessibilityIdentifier = Identifiers.labDemoClose
        navigationItem.rightBarButtonItem = UIBarButtonItem.kindLabel(.uiKit)
    }

    override func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        products.count
    }

    override func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: Self.cellID, for: indexPath)
        cell.contentConfiguration = products[indexPath.row].listContent
        cell.accessoryType = .disclosureIndicator
        cell.accessibilityIdentifier = Identifiers.uiKitListRow
        return cell
    }

    override func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(at: indexPath, animated: true)
        onSelect(products[indexPath.row])
    }
}

extension UIBarButtonItem {
    // The kind a screen is built in, as text in the bar that does nothing.
    static func kindLabel(_ kind: FlowKind) -> UIBarButtonItem {
        let label = UILabel()
        label.text = kind.title
        label.font = .preferredFont(forTextStyle: .caption1)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = UIColor(Palette.brand.color)
        return UIBarButtonItem(customView: label)
    }
}

extension Product {
    // The product as a UIKit list row draws it.
    fileprivate var listContent: UIListContentConfiguration {
        // `var` because a content configuration is a value UIKit asks to fill in.
        var content = UIListContentConfiguration.subtitleCell()
        content.text = name
        content.secondaryText = category
        return content
    }
}

// The product in SwiftUI that the UIKit list pushes.
struct HostedProductView: View {
    let product: Product

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.large) {
                PriceText(product.price)
                    .font(Typography.headline)
                    .foregroundStyle(Palette.accent.color)
                Text(product.summary)
                    .font(Typography.body)
                    .foregroundStyle(Palette.textSecondary.color)
                MessageBanner(
                    tone: .info,
                    title: "SwiftUI screen in a UIKit stack",
                    detail: "Hosted in a UIHostingController. Same router, same back button, same swipe."
                )
                .accessibilityIdentifier(Identifiers.hostedProduct)
            }
            .padding(Spacing.large)
        }
        .background(Palette.background.color)
    }
}
