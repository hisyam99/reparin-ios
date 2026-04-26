import ComposableArchitecture
import Foundation
import Moya

@Reducer
struct DashboardFeature {
    @ObservableState
    struct State: Equatable {
        var featuredProducts: [Product] = []
        var phase: ViewPhase = .idle
    }

    enum Action: Equatable {
        case onAppear
        case productsResponse(Result<[Product], ProductError>)
    }

    let provider: MoyaProvider<ProductAPI>

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                guard state.phase == .idle else { return .none }
                state.phase = .loading
                return .run { @MainActor send in
                    do {
                        let response = try await provider.asyncRequest(.getProducts(page: 1, limit: 8))
                        let products = try JSONDecoder().decode([Product].self, from: response.data)
                        send(.productsResponse(.success(products)))
                    } catch let decodingError as DecodingError {
                        send(.productsResponse(.failure(.decodingError("Decode gagal: \(decodingError.localizedDescription)"))))
                    } catch {
                        send(.productsResponse(.failure(.networkError("Gagal memuat dashboard."))))
                    }
                }

            case let .productsResponse(.success(products)):
                state.phase = .loaded
                state.featuredProducts = Array(products.prefix(4))
                return .none

            case .productsResponse(.failure):
                state.phase = .failed("Dashboard gagal dimuat.")
                return .none
            }
        }
    }
}
