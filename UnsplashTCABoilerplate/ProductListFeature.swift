import ComposableArchitecture
import Foundation

enum ViewPhase: Equatable {
    case idle
    case loading
    case loaded
    case failed(String)
}

@Reducer
struct ProductListFeature {
    @ObservableState
    struct State: Equatable {
        var products: [Product] = []
        var page: Int = 1
        var phase: ViewPhase = .idle
        var isPaginating: Bool = false
        var isRequestInFlight: Bool = false
    }

    enum Action: Equatable {
        case fetchProducts
        case loadNextPage
        case refresh
        case productsResponse(Result<[Product], ProductError>)
    }

    @Dependency(\.productClient) var productClient

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .fetchProducts:
                guard !state.isRequestInFlight else { return .none }
                state.isRequestInFlight = true

                if state.products.isEmpty {
                    state.phase = .loading
                } else {
                    state.isPaginating = true
                }

                return .run { @MainActor [page = state.page] send in
                    do {
                        let products = try await productClient.fetchProducts(page, 20)
                        send(.productsResponse(.success(products)))
                    } catch let decodingError as DecodingError {
                        send(.productsResponse(.failure(.decodingError("Decode gagal: \(decodingError.localizedDescription)"))))
                    } catch {
                        send(.productsResponse(.failure(.networkError("Gagal memuat product. Tarik ke bawah untuk refresh."))))
                    }
                }
                .cancellable(id: "ProductListFeature.fetchProducts", cancelInFlight: true)

            case let .productsResponse(.success(products)):
                state.isRequestInFlight = false
                state.isPaginating = false
                state.phase = .loaded
                state.products.append(contentsOf: products)
                return .none

            case let .productsResponse(.failure(error)):
                state.isRequestInFlight = false
                state.isPaginating = false
                state.phase = .failed(error.localizedDescription)
                return .none

            case .loadNextPage:
                guard !state.isRequestInFlight, state.phase == .loaded else { return .none }
                state.page += 1
                return .send(.fetchProducts)

            case .refresh:
                state.page = 1
                state.products = []
                state.phase = .idle
                state.isPaginating = false
                state.isRequestInFlight = false
                return .concatenate(
                    .cancel(id: "ProductListFeature.fetchProducts"),
                    .send(.fetchProducts)
                )
            }
        }
    }
}
