let router = StackRouter()

router.push(ProductRoute(id: 42))

let outcome = router.popTo(
    CartRoute.self,
    else: .popToRoot
)
// recovered routeNotInPath by=popToRoot
