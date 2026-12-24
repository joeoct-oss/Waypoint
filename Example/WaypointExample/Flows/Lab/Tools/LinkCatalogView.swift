//
//  LinkCatalogView.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleNavigation
import SwiftUI

// The Lab's link catalog (LK-04): every pattern the app opens, with the route it leads to, and the
// file a website needs so iOS opens its links in the app, made from the same patterns.
package struct LinkCatalogView: View {
    package var body: some View {
        List {
            Section("\(LinkPattern.allCases.count) patterns") {
                ForEach(LinkPattern.allCases, id: \.self) { pattern in
                    makeRow(for: pattern)
                }
            }
            Section {
                MessageBanner(
                    tone: .info,
                    title: "Matches the website",
                    detail: "The apple-app-site-association file is made from these patterns."
                )
                ShareLink("Export applinks JSON", item: AppLinksFile.json)
                    .accessibilityIdentifier(Identifiers.linkExport)
            }
        }
        .exampleList()
    }

    package init() { }

    private func makeRow(for pattern: LinkPattern) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            OutputText(pattern.rawValue)
            Text(pattern.routeName)
                .font(Typography.footnote)
                .foregroundStyle(Palette.textTertiary.color)
        }
    }
}
