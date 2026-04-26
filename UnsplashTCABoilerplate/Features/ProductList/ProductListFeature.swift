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
        var categories: [CategoryItem] = []
        var selectedCategoryID: String?
        var cityFilter: String = ""
        var searchQuery: String = ""
        var phase: ViewPhase = .idle
        var isRequestInFlight: Bool = false
    }

    enum Action: Equatable {
        case fetchProducts
        case refresh
        case categorySelected(String?)
        case cityChanged(String)
        case searchChanged(String)
        case productsResponse(Result<[Product], ProductError>)
        case categoriesResponse(Result<[CategoryItem], ProductError>)
    }

    @Dependency(\.productClient) var productClient

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .fetchProducts:
                guard !state.isRequestInFlight else { return .none }
                state.isRequestInFlight = true
                state.phase = .loading

                return .run { @MainActor [
                    query = state.searchQuery,
                    categoryID = state.selectedCategoryID,
                    city = state.cityFilter
                ] send in
                    do {
                        async let products = productClient.fetchProducts(
                            query.isEmpty ? nil : query,
                            categoryID,
                            city.isEmpty ? nil : city
                        )
                        async let categories = productClient.fetchCategories()
                        await send(.productsResponse(.success(try products)))
                        await send(.categoriesResponse(.success(try categories)))
                    } catch let error as ProductError {
                        send(.productsResponse(.failure(error)))
                    } catch {
                        send(.productsResponse(.failure(.networkError("Gagal memuat service. Tarik ke bawah untuk refresh."))))
                    }
                }
                .cancellable(id: "ProductListFeature.fetchServices", cancelInFlight: true)

            case let .productsResponse(.success(products)):
                state.isRequestInFlight = false
                state.phase = .loaded
                state.products = products
                return .none

            case let .productsResponse(.failure(error)):
                state.isRequestInFlight = false
                state.phase = .failed(error.localizedDescription)
                return .none

            case let .categoriesResponse(.success(categories)):
                state.categories = categories
                return .none

            case .categoriesResponse(.failure):
                state.categories = []
                return .none

            case let .categorySelected(categoryID):
                state.selectedCategoryID = categoryID
                return .send(.fetchProducts)

            case let .cityChanged(value):
                state.cityFilter = value
                return .none

            case let .searchChanged(value):
                state.searchQuery = value
                return .none

            case .refresh:
                return .concatenate(
                    .cancel(id: "ProductListFeature.fetchServices"),
                    .send(.fetchProducts)
                )
            }
        }
    }
}
