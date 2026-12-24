//
//  RootSwitchViews.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleDesignSystem
import ExampleStore
import SwiftUI

// Draws the root switch demo: the login or the tabs, and the sheet over them.
//
// Stand-in for Waypoint: app root and drawn tabs. To port, delete this once Waypoint draws a root
// router's flows, their tab bar and what they present.
package struct RootSwitchFlowView: View {
    package let demo: RootSwitchCoordinator

    package var body: some View {
        content
            .animation(.default, value: demo.root)
            .sheet(
                isPresented: Binding(reading: demo.isShowingSheet, writing: demo.syncSheet),
                onDismiss: demo.releaseSheet
            ) {
                demo.makeSheetFlow()
            }
    }

    @ViewBuilder
    private var content: some View {
        if let tabs = demo.tabs {
            RootSwitchTabsView(tabs: tabs)
        } else {
            RootSwitchLoginView(demo: demo)
        }
    }
}

// The demo's tab bar, bound to its tab router.
package struct RootSwitchTabsView: View {
    package let tabs: RootSwitchTabsCoordinator

    package var body: some View {
        TabView(selection: Binding(reading: tabs.router.selection, writing: select)) {
            ForEach(tabs.router.state.tabs, id: \.self) { tab in
                tabs.child(for: tab)
                    .view
                    .tabItem { Label(tab.title, systemImage: tab.symbolName) }
                    .tag(tab)
            }
        }
        .accessibilityIdentifier(Identifiers.rootTabs)
    }

    private func select(_ tab: DemoTab) {
        tabs.router.select(tab)
    }
}

// The demo's login (LG-01): email and password, what went wrong under them, and a way in with the
// demo account. It runs outside the shop's accounts, so nothing the reader does here signs the shop
// in or out.
package struct RootSwitchLoginView: View {
    package let demo: RootSwitchCoordinator

    // `var` because the Email field writes it.
    @State private var email: String
    // `var` because the Password field writes it.
    @State private var password: String

    private var canSignIn: Bool {
        !email.isEmpty && !password.isEmpty && !demo.isWorking
    }

    private var closeItem: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Close", systemImage: "xmark", action: demo.close)
                .accessibilityIdentifier(Identifiers.labDemoClose)
        }
    }

    package var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.large) {
                    titles
                    fields
                    error
                }
                .padding(Spacing.large)
            }
            .background(Palette.background.color)
            .navigationTitle("Login")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { closeItem }
            .bottomActionBar { actions }
        }
        .accessibilityIdentifier(Identifiers.rootLogin)
    }

    private var titles: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            Text(demo.loginTitle)
                .font(Typography.display)
                .foregroundStyle(Palette.text.color)
            Text("Sign in to the example shop.")
                .font(Typography.callout)
                .foregroundStyle(Palette.textSecondary.color)
        }
    }

    @ViewBuilder
    private var fields: some View {
        LabeledField(
            title: "Email",
            identifier: Identifiers.rootLoginEmail,
            text: $email
        )
        .textInputAutocapitalization(.never)
        .keyboardType(.emailAddress)
        LabeledField(
            title: "Password",
            identifier: Identifiers.rootLoginPassword,
            isSecure: true,
            text: $password
        )
    }

    @ViewBuilder
    private var error: some View {
        if let message = demo.errorMessage {
            MessageBanner(
                tone: .error,
                title: message
            )
            .accessibilityIdentifier(Identifiers.rootLoginError)
        }
    }

    private var actions: some View {
        VStack(spacing: Spacing.medium) {
            PrimaryActionButton(
                title: demo.isWorking ? "Signing in" : "Sign in",
                identifier: Identifiers.rootLoginSubmit,
                action: signIn
            )
            .disabled(!canSignIn)
            SecondaryActionButton(
                title: "Use the demo account",
                identifier: Identifiers.rootLoginDemoAccount,
                action: demo.signInWithDemoAccount
            )
            .disabled(demo.isWorking)
        }
        .padding(Spacing.large)
    }

    package init(demo: RootSwitchCoordinator) {
        self.demo = demo
        _email = State(initialValue: "")
        _password = State(initialValue: "")
    }

    private func signIn() {
        demo.signIn(email: email, password: password)
    }
}

// One tab of the demo. Shop says who signed in and opens the details; Account signs out, which an
// alert confirms first (LG-03).
//
// Stand-in for Waypoint: alerts. To port, delete `isAskingToSignOut` and ask the tab's router to
// present the alert.
package struct RootSwitchTabView: View {
    package let tab: DemoTab
    package let products: [Product]
    @Bindable package var demo: RootSwitchCoordinator

    private var closeItem: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Close", systemImage: "xmark", action: demo.close)
                .accessibilityIdentifier(Identifiers.labDemoClose)
        }
    }

    package var body: some View {
        List {
            content
        }
        .exampleList()
        .navigationTitle(tab.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { closeItem }
        .alert("Sign out?", isPresented: $demo.isAskingToSignOut) {
            Button("Sign out", role: .destructive, action: demo.signOut)
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("The demo switches the root back to the login. Your cart is kept.")
        }
    }

    @ViewBuilder
    private var content: some View {
        switch tab {
        case .shop:
            shop
        case .account:
            account
        case .search, .cart:
            otherTab
        }
    }

    private var otherTab: some View {
        LabNote(
            title: tab.title,
            detail: "This tab has a stack of its own, made new by the last sign in."
        )
    }

    @ViewBuilder
    private var shop: some View {
        Section {
            MessageBanner(
                tone: .success,
                title: "Signed in as Sam",
                detail: "The demo coordinator switched the root from the login to these tabs."
            )
            queuedNote
            Button("Show details", action: demo.showDetails)
                .accessibilityIdentifier(Identifiers.detailsOpen)
        }
        Section("Picked for you") {
            ForEach(products) { product in
                ProductRowContent(product: product, detail: product.category)
            }
        }
    }

    @ViewBuilder
    private var queuedNote: some View {
        if let outcome = demo.queuedOutcome {
            LabeledContent("What's new was", value: outcome)
                .accessibilityIdentifier(Identifiers.queuedOutcome)
        }
    }

    private var account: some View {
        Section {
            LabeledContent("Sam Rivera", value: "sam@example.com")
            Button("Sign out", role: .destructive, action: demo.askToSignOut)
                .accessibilityIdentifier(Identifiers.rootSignOut)
        }
    }
}
