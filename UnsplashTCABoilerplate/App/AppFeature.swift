import ComposableArchitecture

@Reducer
struct AppFeature {
    @ObservableState
    struct State: Equatable {
        var selectedTab: Tab = .dashboard
        var dashboard = DashboardFeature.State()
        var productList = ProductListFeature.State()
    }

    enum Action: Equatable {
        case selectTab(Tab)
        case dashboard(DashboardFeature.Action)
        case productList(ProductListFeature.Action)
    }

    enum Tab: Hashable {
        case dashboard
        case products
    }

    var body: some Reducer<State, Action> {
        Scope(state: \.dashboard, action: \.dashboard) {
            DashboardFeature()
        }
        Scope(state: \.productList, action: \.productList) {
            ProductListFeature()
        }
        Reduce { state, action in
            switch action {
            case let .selectTab(tab):
                state.selectedTab = tab
                return .none
            case .dashboard, .productList:
                return .none
            }
        }
    }
}
