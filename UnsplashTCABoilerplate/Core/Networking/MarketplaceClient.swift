import ComposableArchitecture
import Foundation
@preconcurrency import Moya

final class AuthTokenStore: @unchecked Sendable {
    static let shared = AuthTokenStore()
    private let key = "marketplace.auth.token"
    private let lock = NSLock()

    var token: String? {
        get {
            lock.lock()
            defer { lock.unlock() }
            return UserDefaults.standard.string(forKey: key)
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            if let newValue, !newValue.isEmpty {
                UserDefaults.standard.set(newValue, forKey: key)
            } else {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
    }
}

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

extension MarketplaceClient: DependencyKey {
    static let liveValue: MarketplaceClient = {
        let tokenStore = AuthTokenStore.shared
        let provider = MoyaProvider<MarketplaceAPI>(
            plugins: [
                AccessTokenPlugin { _ in tokenStore.token ?? "" },
                NetworkLoggerPlugin(configuration: .init(logOptions: .verbose))
            ]
        )
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .useDefaultKeys

        func ensureSuccess(_ response: Response) throws {
            guard (200..<300).contains(response.statusCode) else {
                if response.statusCode == 401 {
                    throw ServiceError.unauthorized
                }
                let body = String(data: response.data, encoding: .utf8) ?? "Unknown error"
                throw ServiceError.networkError("HTTP \(response.statusCode): \(body)")
            }
        }

        return MarketplaceClient(
            register: { name, email, password in
                let response = try await provider.asyncRequest(.register(name: name, email: email, password: password))
                try ensureSuccess(response)
                let auth = try decoder.decode(AuthResult.self, from: response.data)
                tokenStore.token = auth.token
                return auth.user
            },
            login: { email, password in
                let response = try await provider.asyncRequest(.login(email: email, password: password))
                try ensureSuccess(response)
                let auth = try decoder.decode(AuthResult.self, from: response.data)
                tokenStore.token = auth.token
                return auth.user
            },
            logout: {
                tokenStore.token = nil
            },
            me: {
                guard let token = tokenStore.token, !token.isEmpty else {
                    throw ServiceError.unauthorized
                }
                let response = try await provider.asyncRequest(.me)
                try ensureSuccess(response)
                return try decoder.decode(AppUser.self, from: response.data)
            },
            fetchCategories: {
                let response = try await provider.asyncRequest(.getCategories)
                try ensureSuccess(response)
                return try decoder.decode([CategoryItem].self, from: response.data)
            },
            fetchProviders: {
                let response = try await provider.asyncRequest(.getProviders)
                try ensureSuccess(response)
                return try decoder.decode([ProviderItem].self, from: response.data)
            },
            fetchServices: { query, categoryID, city in
                let response = try await provider.asyncRequest(.getServices(query: query, categoryID: categoryID, city: city))
                try ensureSuccess(response)
                return try decoder.decode([Service].self, from: response.data)
            },
            fetchServiceDetail: { id in
                let response = try await provider.asyncRequest(.getServiceDetail(id: id))
                try ensureSuccess(response)
                return try decoder.decode(Service.self, from: response.data)
            },
            fetchBookings: {
                guard let token = tokenStore.token, !token.isEmpty else {
                    throw ServiceError.unauthorized
                }
                let response = try await provider.asyncRequest(.getBookings)
                try ensureSuccess(response)
                return try decoder.decode([BookingItem].self, from: response.data)
            },
            createBooking: { serviceID, scheduledAtISO8601, customerNote in
                guard let token = tokenStore.token, !token.isEmpty else {
                    throw ServiceError.unauthorized
                }
                let response = try await provider.asyncRequest(
                    .createBooking(serviceID: serviceID, scheduledAtISO8601: scheduledAtISO8601, customerNote: customerNote)
                )
                try ensureSuccess(response)
                return try decoder.decode(BookingItem.self, from: response.data)
            },
            fetchReviews: { serviceID in
                let response = try await provider.asyncRequest(.getReviews(serviceID: serviceID))
                try ensureSuccess(response)
                return try decoder.decode([ReviewItem].self, from: response.data)
            }
        )
    }()
}

extension DependencyValues {
    var marketplaceClient: MarketplaceClient {
        get { self[MarketplaceClient.self] }
        set { self[MarketplaceClient.self] = newValue }
    }
}
