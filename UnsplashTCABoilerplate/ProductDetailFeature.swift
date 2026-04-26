import ComposableArchitecture

@Reducer
struct ProductDetailFeature {
    @ObservableState
    struct State: Equatable {
        var product: Product
    }

    enum Action: Equatable {
        case noop
    }

    var body: some Reducer<State, Action> {
        Reduce { _, _ in
            .none
        }
    }
}
