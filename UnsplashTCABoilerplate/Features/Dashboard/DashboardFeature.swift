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
        var bookings: [BookingItem] = []
        var me: AppUser?
        var phase: ViewPhase = .idle
        var email: String = ""
        var password: String = ""
        var name: String = ""
        var authMessage: String?
    }

    enum Action: Equatable {
        case onAppear
        case dashboardLoaded(Result<DashboardPayload, ProductError>)
        case bookingsLoaded(Result<[BookingItem], ProductError>)
        case emailChanged(String)
        case passwordChanged(String)
        case nameChanged(String)
        case registerTapped
        case loginTapped
        case logoutTapped
        case authFinished(Result<AppUser, ProductError>)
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
                return .run { @MainActor send in
                    do {
                        _ = try await productClient.me()
                        let bookings = try await productClient.fetchBookings()
                        send(.bookingsLoaded(.success(bookings)))
                    } catch let error as ProductError {
                        send(.bookingsLoaded(.failure(error)))
                    } catch {
                        send(.bookingsLoaded(.failure(.networkError("Gagal memuat booking."))))
                    }
                }

            case .dashboardLoaded(.failure):
                state.phase = .failed("Dashboard gagal dimuat.")
                return .none

            case let .bookingsLoaded(.success(bookings)):
                state.bookings = bookings
                return .none

            case .bookingsLoaded(.failure):
                state.bookings = []
                return .none

            case let .emailChanged(value):
                state.email = value
                return .none

            case let .passwordChanged(value):
                state.password = value
                return .none

            case let .nameChanged(value):
                state.name = value
                return .none

            case .registerTapped:
                return .run { [name = state.name, email = state.email, password = state.password] send in
                    do {
                        let user = try await productClient.register(name, email, password)
                        await send(.authFinished(.success(user)))
                    } catch let error as ProductError {
                        await send(.authFinished(.failure(error)))
                    } catch {
                        await send(.authFinished(.failure(.networkError("Register gagal."))))
                    }
                }

            case .loginTapped:
                return .run { [email = state.email, password = state.password] send in
                    do {
                        let user = try await productClient.login(email, password)
                        await send(.authFinished(.success(user)))
                    } catch let error as ProductError {
                        await send(.authFinished(.failure(error)))
                    } catch {
                        await send(.authFinished(.failure(.networkError("Login gagal."))))
                    }
                }

            case .logoutTapped:
                productClient.logout()
                state.me = nil
                state.bookings = []
                state.authMessage = "Berhasil logout."
                return .none

            case let .authFinished(.success(user)):
                state.me = user
                state.authMessage = "Halo, \(user.name)."
                return .run { send in
                    do {
                        let bookings = try await productClient.fetchBookings()
                        await send(.bookingsLoaded(.success(bookings)))
                    } catch let error as ProductError {
                        await send(.bookingsLoaded(.failure(error)))
                    } catch {
                        await send(.bookingsLoaded(.failure(.networkError("Gagal memuat booking."))))
                    }
                }

            case let .authFinished(.failure(error)):
                state.authMessage = error.localizedDescription
                return .none
            }
        }
    }
}
