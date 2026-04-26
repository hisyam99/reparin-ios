import Alamofire
import Foundation
@preconcurrency import Moya

enum ProductListAPI {
    case getProducts(page: Int, limit: Int)
}

extension ProductListAPI: TargetType {
    var baseURL: URL {
        URL(string: "https://picsum.photos")!
    }

    var path: String {
        "/v2/list"
    }

    var method: Moya.Method {
        Alamofire.HTTPMethod.get
    }

    var task: Task {
        switch self {
        case let .getProducts(page, limit):
            .requestParameters(
                parameters: ["page": page, "limit": limit],
                encoding: Alamofire.URLEncoding.default
            )
        }
    }

    var headers: [String: String]? {
        ["Content-Type": "application/json"]
    }

    var sampleData: Data {
        Data()
    }
}
