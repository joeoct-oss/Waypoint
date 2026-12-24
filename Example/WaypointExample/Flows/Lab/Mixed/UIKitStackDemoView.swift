//
//  UIKitStackDemoView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import ExampleStore
import SwiftUI
import Waypoint

// The UIKit stack demo, on the router its coordinator keeps. Reading the path here redraws the
// navigation controller on each change.
struct UIKitStackDemoView: View {
    // `var` because SwiftUI keeps the first coordinator it is given.
    @State var demo: UIKitStackCoordinator
    let onClose: () -> Void

    var body: some View {
        UIKitStack(demo: demo, path: demo.router.state.path, onClose: onClose)
            .ignoresSafeArea()
    }
}

// Conformances:
// - `UIViewControllerRepresentable`, so SwiftUI's cover shows the navigation controller.
private struct UIKitStack: UIViewControllerRepresentable {
    let demo: UIKitStackCoordinator
    let path: [AnyRoute]
    let onClose: () -> Void

    func makeUIViewController(context: Context) -> MirroringNavigationController {
        let list = ProductTableController(
            products: demo.products,
            onSelect: demo.showProduct,
            onClose: onClose
        )
        return MirroringNavigationController(
            root: list,
            makeScreen: makeScreen,
            onBack: demo.keepScreens
        )
    }

    func updateUIViewController(
        _ controller: MirroringNavigationController,
        context: Context
    ) {
        controller.show(path)
    }

    private func makeScreen(for route: AnyRoute) -> UIViewController {
        guard let product = demo.product(for: route) else {
            return UIViewController()
        }
        let screen = UIHostingController(rootView: HostedProductView(product: product))
        screen.title = product.name
        screen.navigationItem.rightBarButtonItem = UIBarButtonItem.kindLabel(.swiftUI)
        return screen
    }
}
