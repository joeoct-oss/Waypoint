//
//  router.swift
//  Waypoint
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

let router = StackRouter()
router.register(ProductRoute.self)

router.push(ProductRoute(id: 42))

let outcome = router.popTo(
    CartRoute.self,
    else: .popToRoot
)
// recovered routeNotInPath by=popToRoot
