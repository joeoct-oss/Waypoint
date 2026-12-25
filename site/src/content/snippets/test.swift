@Test @MainActor
func buyPushesCart() {
    let router = StackRouter()
    router.register(CartRoute.self)
    let model = ProductModel(navigation: router.navigator(for: ShopFlow.self))

    model.buy()

    #expect(router.last(CartRoute.self) != nil)
}
