//
//  LabDependencies.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleServices
import ExampleStore
import WaypointCore

// What the Navigation Lab's demo flows use, from `AppServices.labDependencies()`: the catalog its
// product demos show, the navigation configuration its own routers start with, and the event log a
// finished demo shows its lines from. A test that reads no events leaves the log out.
package struct LabDependencies {
    package let catalog: any ProductCatalog
    package let navigation: NavigationConfiguration
    package let events: EventLog

    package init(
        catalog: any ProductCatalog,
        navigation: NavigationConfiguration,
        events: EventLog? = nil
    ) {
        self.catalog = catalog
        self.navigation = navigation
        self.events = events ?? EventLog()
    }
}
