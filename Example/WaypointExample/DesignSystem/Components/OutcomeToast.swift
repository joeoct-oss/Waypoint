//
//  OutcomeToast.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import SwiftUI

// The toast that reports what a call did: a title, and the outcome in code type under it. It is
// dark in both appearances, so it reads over any screen, and floats on the raised shadow.
package struct OutcomeToast: View {
    package let symbolName: String
    package let tint: ColorToken
    package let title: String
    package let outcome: String
    package let outcomeTint: ColorToken

    package var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.medium) {
            Image(systemName: symbolName)
                .foregroundStyle(tint.color)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.extraSmall) {
                Text(title)
                    .font(Typography.callout.weight(.semibold))
                    .foregroundStyle(Palette.onToast.color)
                Text(outcome)
                    .font(Typography.code)
                    .foregroundStyle(outcomeTint.color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Spacing.medium)
        .background(Palette.toast.color, in: RoundedRectangle(cornerRadius: Radius.card))
        .raised()
        .accessibilityElement(children: .combine)
    }

    package init(
        symbolName: String,
        tint: ColorToken,
        title: String,
        outcome: String,
        outcomeTint: ColorToken
    ) {
        self.symbolName = symbolName
        self.tint = tint
        self.title = title
        self.outcome = outcome
        self.outcomeTint = outcomeTint
    }

    // A call that worked, such as an address saved.
    package static func success(
        title: String,
        outcome: String
    ) -> OutcomeToast {
        OutcomeToast(
            symbolName: MessageTone.success.symbolName,
            tint: Palette.toastSuccess,
            title: title,
            outcome: outcome,
            outcomeTint: Palette.toastDetail
        )
    }

    // A call that was refused and changed nothing, such as a link with no route.
    package static func refused(
        title: String,
        outcome: String
    ) -> OutcomeToast {
        OutcomeToast(
            symbolName: MessageTone.warning.symbolName,
            tint: Palette.toastAmber,
            title: title,
            outcome: outcome,
            outcomeTint: Palette.toastDetail
        )
    }

    // A call strict mode counted as a failure, with its file and line.
    package static func failed(
        title: String,
        outcome: String
    ) -> OutcomeToast {
        OutcomeToast(
            symbolName: MessageTone.error.symbolName,
            tint: Palette.toastError,
            title: title,
            outcome: outcome,
            outcomeTint: Palette.toastError
        )
    }

    // A call a fallback recovered: amber, never red, because the call worked.
    package static func recovered(
        title: String,
        outcome: String
    ) -> OutcomeToast {
        OutcomeToast(
            symbolName: "arrow.uturn.backward.circle.fill",
            tint: Palette.toastAmber,
            title: title,
            outcome: outcome,
            outcomeTint: Palette.toastAmber
        )
    }
}
