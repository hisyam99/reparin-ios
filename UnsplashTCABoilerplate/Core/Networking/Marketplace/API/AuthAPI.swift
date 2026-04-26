import Alamofire
import Foundation
@preconcurrency import Moya

enum AuthAPI {
    case register(name: String, email: String, password: String)
    case login(email: String, password: String)
    case me
}

extension AuthAPI: TargetType {
    var baseURL: URL { URL(string: "http://127.0.0.1:8081")! }

    var path: String {
        switch self {
        case .register:
            return "/api/v1/auth/register"
        case .login:
            return "/api/v1/auth/login"
        case .me:
            return "/api/v1/auth/me"
        }
    }

    var method: Moya.Method {
        switch self {
        case .register, .login:
            return .post
        case .me:
            return .get
        }
    }

    var task: Task {
        switch self {
        case let .register(name, email, password):
            return .requestParameters(
                parameters: ["name": name, "email": email, "password": password],
                encoding: JSONEncoding.default
            )
        case let .login(email, password):
            return .requestParameters(
                parameters: ["email": email, "password": password],
                encoding: JSONEncoding.default
            )
        case .me:
            return .requestPlain
        }
    }

    var headers: [String: String]? {
        var headers: [String: String] = ["Content-Type": "application/json"]
        if case .me = self, let token = AuthTokenStore.shared.token, !token.isEmpty {
            headers["Authorization"] = "Bearer \(token)"
        }
        return headers
    }

    var sampleData: Data { Data() }
}
