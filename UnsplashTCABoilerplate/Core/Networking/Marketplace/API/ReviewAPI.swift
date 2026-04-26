import Alamofire
import Foundation
@preconcurrency import Moya

enum ReviewAPI {
    case getReviews(serviceID: String?)
}

extension ReviewAPI: TargetType {
    var baseURL: URL { URL(string: "http://127.0.0.1:8081")! }

    var path: String { "/api/v1/reviews" }

    var method: Moya.Method { .get }

    var task: Task {
        switch self {
        case let .getReviews(serviceID):
            var params: [String: Any] = [:]
            if let serviceID, !serviceID.isEmpty { params["serviceID"] = serviceID }
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        }
    }

    var headers: [String: String]? {
        ["Content-Type": "application/json"]
    }

    var sampleData: Data { Data() }
}
