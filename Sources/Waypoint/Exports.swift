//
//  Exports.swift
//  Waypoint
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// Apps import only `Waypoint`, the one UI product, and get the core's routes, routers and
// outcomes with it. Code that draws nothing may import `WaypointCore` alone, so it stays free of
// UI frameworks.
@_exported import WaypointCore

// A probe of the review flow adds this line; its pull request is closed, not merged.

#if canImport(os)
    // Apps that import Waypoint get `OSLogHandler` and `LogConfiguration.osLog()` with no extra
    // import, because the unified log target is not a product of its own.
    @_exported import WaypointOSLog
#endif
