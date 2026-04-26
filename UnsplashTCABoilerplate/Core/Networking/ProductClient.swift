import ComposableArchitecture
import Foundation
@preconcurrency import Moya

struct ProductClient {
    var fetchProducts: @MainActor @Sendable (_ page: Int, _ limit: Int) async throws -> [Product]
}

extension ProductClient: DependencyKey {
    static let liveValue: ProductClient = {
        let provider = MoyaProvider<ProductListAPI>(
            plugins: [NetworkLoggerPlugin(configuration: .init(logOptions: .verbose))]
        )
        let decoder = JSONDecoder()

        return ProductClient { page, limit in
            let response = try await provider.asyncRequest(.getProducts(page: page, limit: limit))
            return try decoder.decode([Product].self, from: response.data)
        }
    }()
}

extension DependencyValues {
    var productClient: ProductClient {
        get { self[ProductClient.self] }
        set { self[ProductClient.self] = newValue }
    }
}
