import ComposableArchitecture

@Reducer
struct AppFeature {
    @ObservableState
    struct State: Equatable {
        var selectedTab: Tab = .home
        var home = DashboardFeature.State()
        var services = ProductListFeature.State()
        var bookings = BookingsFeature.State()
        var account = AccountFeature.State()
    }

    enum Action: Equatable {
        case selectTab(Tab)
        case home(DashboardFeature.Action)
        case services(ProductListFeature.Action)
        case bookings(BookingsFeature.Action)
        case account(AccountFeature.Action)
    }

    enum Tab: Hashable {
        case home
        case services
        case bookings
        case account
    }

    var body: some Reducer<State, Action> {
        Scope(state: \.home, action: \.home) {
            DashboardFeature()
        }
        Scope(state: \.services, action: \.services) {
            ProductListFeature()
        }
        Scope(state: \.bookings, action: \.bookings) {
            BookingsFeature()
        }
        Scope(state: \.account, action: \.account) {
            AccountFeature()
        }
        Reduce { state, action in
            switch action {
            case let .selectTab(tab):
                state.selectedTab = tab
                return .none
            case .home, .services, .bookings, .account:
                return .none
            }
        }
    }
}
