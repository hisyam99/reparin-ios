import ComposableArchitecture
import Foundation

@Reducer
struct ServiceDetailFeature {
    @ObservableState
    struct State: Equatable {
        var service: Service
        var reviews: [ReviewItem] = []
        var bookingDate: Date = Date().addingTimeInterval(86_400)
        var customerNote: String = ""
        var infoMessage: String?
        var isLoadingReviews: Bool = false
    }

    enum Action: Equatable {
        case onAppear
        case reviewsResponse(Result<[ReviewItem], ServiceError>)
        case bookingDateChanged(Date)
        case customerNoteChanged(String)
        case createBookingTapped
        case bookingCreated(Result<BookingItem, ServiceError>)
    }

    @Dependency(\.marketplaceClient) var marketplaceClient

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                state.isLoadingReviews = true
                return .run { [serviceID = state.service.id] send in
                    do {
                        let reviews = try await marketplaceClient.fetchReviews(serviceID)
                        await send(.reviewsResponse(.success(reviews)))
                    } catch let error as ServiceError {
                        await send(.reviewsResponse(.failure(error)))
                    } catch {
                        await send(.reviewsResponse(.failure(.networkError("Gagal memuat review."))))
                    }
                }

            case let .reviewsResponse(.success(reviews)):
                state.reviews = reviews
                state.isLoadingReviews = false
                return .none

            case let .reviewsResponse(.failure(error)):
                state.reviews = []
                state.isLoadingReviews = false
                state.infoMessage = error.localizedDescription
                return .none

            case let .bookingDateChanged(value):
                state.bookingDate = value
                return .none

            case let .customerNoteChanged(value):
                state.customerNote = value
                return .none

            case .createBookingTapped:
                return .run { [id = state.service.id, bookingDate = state.bookingDate, note = state.customerNote] send in
                    let formatter = ISO8601DateFormatter()
                    formatter.formatOptions = [.withInternetDateTime]
                    do {
                        let booking = try await marketplaceClient.createBooking(id, formatter.string(from: bookingDate), note)
                        await send(.bookingCreated(.success(booking)))
                    } catch let error as ServiceError {
                        await send(.bookingCreated(.failure(error)))
                    } catch {
                        await send(.bookingCreated(.failure(.networkError("Booking gagal dibuat."))))
                    }
                }

            case let .bookingCreated(.success(booking)):
                state.infoMessage = "Booking berhasil dibuat dengan status \(booking.status)."
                return .none

            case let .bookingCreated(.failure(error)):
                state.infoMessage = error.localizedDescription
                return .none
            }
        }
    }
}
