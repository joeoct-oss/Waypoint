// Conformances:
// - Route, so it can be pushed, presented and saved.
struct ProductRoute: Route {
    let id: Int
}

func showProduct(id: Int) {
    navigator.push(ProductRoute(id: id))
}
