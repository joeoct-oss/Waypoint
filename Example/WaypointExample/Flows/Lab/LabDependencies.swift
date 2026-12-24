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
// product demos show, the navigation configuration its own routers start with, the event log a
// finished demo shows its lines from, and the watch that checks a closed demo went away. A test
// that reads neither leaves them out.
package struct LabDependencies {
    package let catalog: any ProductCatalog
    package let navigation: NavigationConfiguration
    package let events: EventLog
    package let flowWatch: FlowWatch

    package init(
        catalog: any ProductCatalog,
        navigation: NavigationConfiguration,
        events: EventLog? = nil,
        flowWatch: FlowWatch? = nil
    ) {
        self.catalog = catalog
        self.navigation = navigation
        self.events = events ?? EventLog()
        self.flowWatch = flowWatch ?? FlowWatch()
    }
}
