//
//  OutputText.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI

// What Waypoint prints, such as a journey line, a tree or an outcome, or a sample of code: code
// type the reader can select and copy.
package struct OutputText: View {
    package let text: String

    package var body: some View {
        Text(text)
            .font(Typography.code)
            .foregroundStyle(Palette.text.color)
            .textSelection(.enabled)
    }

    package init(_ text: String) {
        self.text = text
    }
}
