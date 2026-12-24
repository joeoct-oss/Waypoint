//
//  AuthDependencies.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleServices

// What the accounts sheet uses, from `AppServices.authDependencies()`: the session it signs in, and
// the auth service that checks the email and password, and the watch that checks a
// closed accounts flow went away.
package struct AuthDependencies {
    package let session: Session
    package let service: any AuthService
    package let flowWatch: FlowWatch

    package init(
        session: Session,
        service: any AuthService,
        flowWatch: FlowWatch? = nil
    ) {
        self.session = session
        self.service = service
        self.flowWatch = flowWatch ?? FlowWatch()
    }
}
