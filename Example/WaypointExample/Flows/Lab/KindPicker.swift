//
//  KindPicker.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import SwiftUI

// The Lab's one switch between SwiftUI and UIKit, which every demo follows.
package struct KindPicker: View {
    package let kind: FlowKind
    package let onSelect: (FlowKind) -> Void

    package var body: some View {
        Picker("Build with", selection: Binding(reading: kind, writing: onSelect)) {
            ForEach(FlowKind.allCases, id: \.self) { kind in
                Text(kind.title)
            }
        }
        .pickerStyle(.segmented)
        .accessibilityIdentifier(Identifiers.labKind)
    }
}
