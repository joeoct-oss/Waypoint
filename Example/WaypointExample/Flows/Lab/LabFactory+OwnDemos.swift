//
//  LabFactory+OwnDemos.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleStore
import SwiftUI

// Builds the demos that keep their own coordinator: the popover, the dialogs, and the ones that mix
// UIKit and SwiftUI.
extension LabFactory {
    // What the older basket screen holds.
    private var basketProducts: [Product] {
        Array(dependencies.catalog.products.prefix(2))
    }

    // A demo that keeps its own coordinator. Close runs `onClose`.
    @ViewBuilder
    package func makeOwnDemo(
        _ demo: LabOwnDemo,
        onClose: @escaping () -> Void
    ) -> some View {
        switch demo {
        case .popover:
            PresentedDetailsView(demo: makePresentedDetails(.popover), onClose: onClose)
        case .sizeGuide:
            PresentedDetailsView(demo: makePresentedDetails(.sizeGuide), onClose: onClose)
        case .dialog(let dialog):
            DialogDemoView(dialog: dialog, onClose: onClose)
        case .uiKitStack:
            UIKitStackDemoView(demo: makeUIKitStack(), onClose: onClose)
        case .existingScreen:
            BasketDemoView(products: basketProducts, starter: makeFlowStarter(), onClose: onClose)
        }
    }

    private func makePresentedDetails(_ content: PresentedDetailsContent) -> PresentedDetailsCoordinator {
        PresentedDetailsCoordinator(content: content, navigation: dependencies.navigation)
    }

    private func makeUIKitStack() -> UIKitStackCoordinator {
        UIKitStackCoordinator(catalog: dependencies.catalog, navigation: dependencies.navigation)
    }

    private func makeFlowStarter() -> HostedFlowStarter {
        HostedFlowStarter(navigation: dependencies.navigation)
    }
}
