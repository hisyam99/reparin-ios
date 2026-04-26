import ComposableArchitecture
import Foundation
@preconcurrency import Moya

extension MarketplaceClient: DependencyKey {
    static let liveValue: MarketplaceClient = {
        let tokenStore = AuthTokenStore.shared
        let provider = MoyaProvider<MultiTarget>(plugins: [NetworkLoggerPlugin(configuration: .init(logOptions: .verbose))])
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .useDefaultKeys

        func request(_ target: any TargetType) async throws -> Response {
            try await provider.asyncRequest(MultiTarget(target))
        }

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
                let response = try await request(AuthAPI.register(name: name, email: email, password: password))
                try ensureSuccess(response)
                let auth = try decoder.decode(AuthResult.self, from: response.data)
                tokenStore.token = auth.token
                return auth.user
            },
            login: { email, password in
                let response = try await request(AuthAPI.login(email: email, password: password))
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
                let response = try await request(AuthAPI.me)
                try ensureSuccess(response)
                return try decoder.decode(AppUser.self, from: response.data)
            },
            fetchCategories: {
                let response = try await request(CatalogAPI.getCategories)
                try ensureSuccess(response)
                return try decoder.decode([CategoryItem].self, from: response.data)
            },
            fetchProviders: {
                let response = try await request(CatalogAPI.getProviders)
                try ensureSuccess(response)
                return try decoder.decode([ProviderItem].self, from: response.data)
            },
            fetchServices: { query, categoryID, city in
                let response = try await request(CatalogAPI.getServices(query: query, categoryID: categoryID, city: city))
                try ensureSuccess(response)
                return try decoder.decode([Service].self, from: response.data)
            },
            fetchServiceDetail: { id in
                let response = try await request(CatalogAPI.getServiceDetail(id: id))
                try ensureSuccess(response)
                return try decoder.decode(Service.self, from: response.data)
            },
            fetchBookings: {
                guard let token = tokenStore.token, !token.isEmpty else {
                    throw ServiceError.unauthorized
                }
                let response = try await request(BookingAPI.getBookings)
                try ensureSuccess(response)
                return try decoder.decode([BookingItem].self, from: response.data)
            },
            createBooking: { serviceID, scheduledAtISO8601, customerNote in
                guard let token = tokenStore.token, !token.isEmpty else {
                    throw ServiceError.unauthorized
                }
                let response = try await request(
                    BookingAPI.createBooking(
                        serviceID: serviceID,
                        scheduledAtISO8601: scheduledAtISO8601,
                        customerNote: customerNote
                    )
                )
                try ensureSuccess(response)
                return try decoder.decode(BookingItem.self, from: response.data)
            },
            fetchReviews: { serviceID in
                let response = try await request(ReviewAPI.getReviews(serviceID: serviceID))
                try ensureSuccess(response)
                return try decoder.decode([ReviewItem].self, from: response.data)
            }
        )
    }()
}
