internal import Alamofire
import Foundation
import Moya

enum ProductAPI {
    case getProducts(page: Int, limit: Int)
}

extension ProductAPI: TargetType {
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
