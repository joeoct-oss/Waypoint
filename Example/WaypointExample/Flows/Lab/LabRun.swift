//
//  LabRun.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleCatalog
import Foundation

// One run of a Lab demo: which demo, and when it was on screen, so the finished panel can pick its
// lines from the event log.
package struct LabRun {
    package let example: LabExample
    package let started: Date
    // `nil` while the demo is still up.
    package let ended: Date?

    package init(
        example: LabExample,
        started: Date,
        ended: Date?
    ) {
        self.example = example
        self.started = started
        self.ended = ended
    }

    package func ending(at date: Date) -> LabRun {
        LabRun(
            example: example,
            started: started,
            ended: date
        )
    }

    package func includes(_ date: Date) -> Bool {
        date >= started && date <= (ended ?? .distantFuture)
    }
}
