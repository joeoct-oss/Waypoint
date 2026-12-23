//
//  LabToolbox.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import ExampleNavigation
import ExampleServices
import SwiftUI

// What the Lab's tools show, and the screens that show it: the window's navigation tree and link
// inbox, its saved place, and what every window shares: the event log, the journey, the closed
// flows and the developer settings. `launchChecks` is what the app found wrong with its routes when
// it started.
package struct LabToolbox {
    package let events: EventLog
    package let journey: Journey
    package let flowWatch: FlowWatch
    package let developer: DeveloperSettings
    package let links: any LinkReceiving
    package let places: any PlaceKeeping
    package let launchChecks: [String]
    package let describeTree: () -> String

    package init(
        events: EventLog,
        journey: Journey,
        flowWatch: FlowWatch,
        developer: DeveloperSettings,
        links: any LinkReceiving,
        places: any PlaceKeeping,
        launchChecks: [String],
        describeTree: @escaping () -> String
    ) {
        self.events = events
        self.journey = journey
        self.flowWatch = flowWatch
        self.developer = developer
        self.links = links
        self.places = places
        self.launchChecks = launchChecks
        self.describeTree = describeTree
    }

    @ViewBuilder
    package func makeTool(_ tool: LabTool) -> some View {
        switch tool {
        case .navigationTree:
            NavigationTreeView(tree: describeTree())
        case .eventLog:
            EventLogView(entries: events.entries)
        case .linkTester:
            LinkTesterView(links: links)
        case .linkCatalog:
            LinkCatalogView()
        case .restoration:
            RestorationView(places: places, developer: developer)
        case .journey:
            JourneyView(journey: journey)
        case .issues:
            IssuesView(events: events, launchChecks: launchChecks)
        case .releasedFlows:
            ReleasedFlowsView(flowWatch: flowWatch)
        case .developerSettings:
            DeveloperSettingsView(developer: developer)
        }
    }
}
