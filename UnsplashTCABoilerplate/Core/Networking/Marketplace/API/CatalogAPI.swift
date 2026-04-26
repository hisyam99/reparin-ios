import Alamofire
import Foundation
@preconcurrency import Moya

enum CatalogAPI {
    case getCategories
    case getProviders
    case getServices(query: String?, categoryID: String?, city: String?)
    case getServiceDetail(id: String)
}

extension CatalogAPI: TargetType {
    var baseURL: URL { URL(string: "http://127.0.0.1:8081")! }

    var path: String {
        switch self {
        case .getCategories:
            return "/api/v1/categories"
        case .getProviders:
            return "/api/v1/providers"
        case .getServices:
            return "/api/v1/services"
        case let .getServiceDetail(id):
            return "/api/v1/services/\(id)"
        }
    }

    var method: Moya.Method { .get }

    var task: Task {
        switch self {
        case let .getServices(query, categoryID, city):
            var params: [String: Any] = [:]
            if let query, !query.isEmpty { params["q"] = query }
            if let categoryID, !categoryID.isEmpty { params["categoryID"] = categoryID }
            if let city, !city.isEmpty { params["city"] = city }
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        default:
            return .requestPlain
        }
    }

    var headers: [String: String]? {
        ["Content-Type": "application/json"]
    }

    var sampleData: Data { Data() }
}
