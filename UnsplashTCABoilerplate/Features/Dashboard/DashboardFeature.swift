import ComposableArchitecture
import Foundation

struct DashboardPayload: Equatable {
    let featured: [Product]
    let categories: [CategoryItem]
    let providers: [ProviderItem]
}

@Reducer
struct DashboardFeature {
    @ObservableState
    struct State: Equatable {
        var featuredProducts: [Product] = []
        var categories: [CategoryItem] = []
        var providers: [ProviderItem] = []
        var phase: ViewPhase = .idle
    }

    enum Action: Equatable {
        case onAppear
        case dashboardLoaded(Result<DashboardPayload, ProductError>)
    }

    @Dependency(\.productClient) var productClient

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                guard state.phase == .idle || state.phase == .loaded else { return .none }
                state.phase = .loading
                return .run { @MainActor send in
                    do {
                        async let services = productClient.fetchProducts(nil, nil, nil)
                        async let categories = productClient.fetchCategories()
                        async let providers = productClient.fetchProviders()
                        let payload = try await DashboardPayload(
                            featured: Array(services.prefix(4)),
                            categories: categories,
                            providers: providers
                        )
                        send(.dashboardLoaded(.success(payload)))
                    } catch let error as ProductError {
                        send(.dashboardLoaded(.failure(error)))
                    } catch {
                        send(.dashboardLoaded(.failure(.networkError("Gagal memuat dashboard."))))
                    }
                }

            case let .dashboardLoaded(.success(data)):
                state.phase = .loaded
                state.featuredProducts = data.featured
                state.categories = data.categories
                state.providers = data.providers
                return .none

            case .dashboardLoaded(.failure):
                state.phase = .failed("Dashboard gagal dimuat.")
                return .none
            }
        }
    }
}
