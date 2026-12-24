//
//  FormErrorSection.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI

// The reason a form's last request failed, such as a wrong password, shown as its own section in
// the design system's error banner.
package struct FormErrorSection: View {
    package let message: String?

    package var body: some View {
        if let message {
            makeSection(message)
        }
    }

    private func makeSection(_ message: String) -> some View {
        Section {
            MessageBanner(tone: .error, title: message)
                .listRowInsets(EdgeInsets())
                .accessibilityIdentifier(Identifiers.authError)
        }
    }
}
