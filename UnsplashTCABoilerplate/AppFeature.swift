import ComposableArchitecture
import Moya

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

    private let provider: MoyaProvider<ProductAPI>

    init(provider: MoyaProvider<ProductAPI>) {
        self.provider = provider
    }

    var body: some Reducer<State, Action> {
        Scope(state: \.dashboard, action: \.dashboard) {
            DashboardFeature(provider: provider)
        }
        Scope(state: \.productList, action: \.productList) {
            ProductListFeature(provider: provider)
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
