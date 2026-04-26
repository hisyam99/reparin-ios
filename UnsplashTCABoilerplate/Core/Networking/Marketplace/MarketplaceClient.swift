import ComposableArchitecture
import Foundation

struct MarketplaceClient {
    var register: @MainActor @Sendable (_ name: String, _ email: String, _ password: String) async throws -> AppUser
    var login: @MainActor @Sendable (_ email: String, _ password: String) async throws -> AppUser
    var logout: @MainActor @Sendable () -> Void
    var me: @MainActor @Sendable () async throws -> AppUser
    var fetchCategories: @MainActor @Sendable () async throws -> [CategoryItem]
    var fetchProviders: @MainActor @Sendable () async throws -> [ProviderItem]
    var fetchServices: @MainActor @Sendable (_ query: String?, _ categoryID: String?, _ city: String?) async throws -> [Service]
    var fetchServiceDetail: @MainActor @Sendable (_ id: String) async throws -> Service
    var fetchBookings: @MainActor @Sendable () async throws -> [BookingItem]
    var createBooking: @MainActor @Sendable (_ serviceID: String, _ scheduledAtISO8601: String, _ customerNote: String?) async throws -> BookingItem
    var fetchReviews: @MainActor @Sendable (_ serviceID: String?) async throws -> [ReviewItem]
}
