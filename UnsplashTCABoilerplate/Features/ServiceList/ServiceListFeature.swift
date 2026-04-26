import ComposableArchitecture
import Foundation

enum ViewPhase: Equatable {
    case idle
    case loading
    case loaded
    case failed(String)
}

@Reducer
struct ServiceListFeature {
    @ObservableState
    struct State: Equatable {
        var services: [Service] = []
        var categories: [CategoryItem] = []
        var selectedCategoryID: String?
        var cityFilter: String = ""
        var searchQuery: String = ""
        var phase: ViewPhase = .idle
        var isRequestInFlight: Bool = false
    }

    enum Action: Equatable {
        case fetchServices
        case refresh
        case categorySelected(String?)
        case cityChanged(String)
        case searchChanged(String)
        case servicesResponse(Result<[Service], ServiceError>)
        case categoriesResponse(Result<[CategoryItem], ServiceError>)
    }

    @Dependency(\.marketplaceClient) var marketplaceClient

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .fetchServices:
                guard !state.isRequestInFlight else { return .none }
                state.isRequestInFlight = true
                state.phase = .loading

                return .run { @MainActor [
                    query = state.searchQuery,
                    categoryID = state.selectedCategoryID,
                    city = state.cityFilter
                ] send in
                    do {
                        async let services = marketplaceClient.fetchServices(
                            query.isEmpty ? nil : query,
                            categoryID,
                            city.isEmpty ? nil : city
                        )
                        async let categories = marketplaceClient.fetchCategories()
                        await send(.servicesResponse(.success(try services)))
                        await send(.categoriesResponse(.success(try categories)))
                    } catch let error as ServiceError {
                        send(.servicesResponse(.failure(error)))
                    } catch {
                        send(.servicesResponse(.failure(.networkError("Gagal memuat service. Tarik ke bawah untuk refresh."))))
                    }
                }
                .cancellable(id: "ServiceListFeature.fetchServices", cancelInFlight: true)

            case let .servicesResponse(.success(services)):
                state.isRequestInFlight = false
                state.phase = .loaded
                state.services = services
                return .none

            case let .servicesResponse(.failure(error)):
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
                return .send(.fetchServices)

            case let .cityChanged(value):
                state.cityFilter = value
                return .none

            case let .searchChanged(value):
                state.searchQuery = value
                return .none

            case .refresh:
                return .concatenate(
                    .cancel(id: "ServiceListFeature.fetchServices"),
                    .send(.fetchServices)
                )
            }
        }
    }
}
