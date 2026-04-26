import ComposableArchitecture
import Foundation

@Reducer
struct BookingsFeature {
    @ObservableState
    struct State: Equatable {
        var items: [BookingItem] = []
        var phase: ViewPhase = .idle
        var message: String?
    }

    enum Action: Equatable {
        case onAppear
        case refresh
        case bookingsResponse(Result<[BookingItem], ServiceError>)
    }

    @Dependency(\.marketplaceClient) var marketplaceClient

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear, .refresh:
                state.phase = .loading
                return .run { send in
                    do {
                        let bookings = try await marketplaceClient.fetchBookings()
                        await send(.bookingsResponse(.success(bookings)))
                    } catch let error as ServiceError {
                        await send(.bookingsResponse(.failure(error)))
                    } catch {
                        await send(.bookingsResponse(.failure(.networkError("Gagal memuat booking."))))
                    }
                }

            case let .bookingsResponse(.success(bookings)):
                state.items = bookings
                state.phase = .loaded
                state.message = bookings.isEmpty ? "Belum ada booking." : nil
                return .none

            case let .bookingsResponse(.failure(error)):
                state.items = []
                state.phase = .failed(error.localizedDescription)
                state.message = error.localizedDescription
                return .none
            }
        }
    }
}
