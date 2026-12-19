//
//  AccountGateSpy.swift
//  ExampleTestSupport
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleDesignSystem
import ExampleNavigation
import SwiftUI
import Understudy
import Waypoint

// An account gate for tests, written by Understudy: each requirement records its calls on a spy,
// and nothing is presented. `AccountGateSpy(isSignedIn:)` says whether the reader has an account.
//
// Conformances:
// - `SheetAccountGating`, so a feature asks it for an account over the stack or over a sheet.
@GenerateSpies
package final class AccountGateSpy: SheetAccountGating {
    // `var` because Understudy records each read of a spied property; the tests never set it.
    @SpiedProperty package var notice: Notice?

    // `var` because Understudy records each read of a spied property; the tests never set it.
    @SpiedProperty package var authSheetOptions: SheetOptions?

    @Spied package func requireAccount(
        for reason: SignInReason,
        then action: @escaping () -> Void
    )

    @Spied package func requireAccount(
        for reason: SignInReason,
        over presenter: StackRouter,
        then action: @escaping () -> Void,
        done: @escaping () -> Void
    )

    @Spied package func isShowingAuth(over router: StackRouter) -> Bool

    @Spied package func authFlow(over router: StackRouter) -> AnyView?

    @Spied package func syncAuth(_ isShowing: Bool)

    @Spied package func finishAuth(over router: StackRouter)
}

extension AccountGateSpy {
    // The reasons the gate was asked for an account: those over the stack, then those over a
    // sheet. A test asks one way, so each list is in the order asked.
    package var reasons: [SignInReason] {
        requireAccountForThenSpy.calls.map(\.reason) + requireAccountForOverThenDoneSpy.calls.map(\.reason)
    }

    // A gate whose reader is signed in, so each action runs at once, or a guest, so none runs.
    package convenience init(isSignedIn: Bool) {
        self.init()
        guard isSignedIn else {
            return
        }
        requireAccountForThenSpy.willAnswer { call in
            call.action()
        }
        requireAccountForOverThenDoneSpy.willAnswer { call in
            call.action()
        }
    }
}
