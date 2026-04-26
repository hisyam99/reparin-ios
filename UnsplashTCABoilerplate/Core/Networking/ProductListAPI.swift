import Alamofire
import Foundation
@preconcurrency import Moya

enum ProductListAPI {
    case register(name: String, email: String, password: String)
    case login(email: String, password: String)
    case me
    case getCategories
    case getProviders
    case getProducts(query: String?, categoryID: String?, city: String?)
    case getProductDetail(id: String)
    case getBookings
    case createBooking(serviceID: String, scheduledAtISO8601: String, customerNote: String?)
    case getReviews(serviceID: String?)
}

extension ProductListAPI: TargetType {
    var baseURL: URL {
        URL(string: "http://127.0.0.1:8081")!
    }

    var path: String {
        switch self {
        case .register:
            return "/api/v1/auth/register"
        case .login:
            return "/api/v1/auth/login"
        case .me:
            return "/api/v1/auth/me"
        case .getCategories:
            return "/api/v1/categories"
        case .getProviders:
            return "/api/v1/providers"
        case .getProducts:
            return "/api/v1/services"
        case let .getProductDetail(id):
            return "/api/v1/services/\(id)"
        case .getBookings, .createBooking:
            return "/api/v1/bookings"
        case .getReviews:
            return "/api/v1/reviews"
        }
    }

    var method: Moya.Method {
        switch self {
        case .register, .login, .createBooking:
            return .post
        default:
            return .get
        }
    }

    var task: Task {
        switch self {
        case let .register(name, email, password):
            return .requestParameters(
                parameters: [
                    "name": name,
                    "email": email,
                    "password": password
                ],
                encoding: JSONEncoding.default
            )
        case let .login(email, password):
            return .requestParameters(
                parameters: [
                    "email": email,
                    "password": password
                ],
                encoding: JSONEncoding.default
            )
        case let .getProducts(query, categoryID, city):
            var params: [String: Any] = [:]
            if let query, !query.isEmpty { params["q"] = query }
            if let categoryID, !categoryID.isEmpty { params["categoryID"] = categoryID }
            if let city, !city.isEmpty { params["city"] = city }
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        case let .createBooking(serviceID, scheduledAtISO8601, customerNote):
            var params: [String: Any] = [
                "serviceID": serviceID,
                "scheduledAt": scheduledAtISO8601
            ]
            if let customerNote, !customerNote.isEmpty {
                params["customerNote"] = customerNote
            }
            return .requestParameters(parameters: params, encoding: JSONEncoding.default)
        case let .getReviews(serviceID):
            var params: [String: Any] = [:]
            if let serviceID, !serviceID.isEmpty { params["serviceID"] = serviceID }
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        default:
            return .requestPlain
        }
    }

    var headers: [String: String]? {
        var headers: [String: String] = ["Content-Type": "application/json"]
        switch self {
        case .me, .getBookings, .createBooking:
            if let token = AuthTokenStore.shared.token, !token.isEmpty {
                headers["Authorization"] = "Bearer \(token)"
            }
        default:
            break
        }
        return headers
    }

    var sampleData: Data {
        Data()
    }
}

extension ProductListAPI: AccessTokenAuthorizable {
    var authorizationType: AuthorizationType? {
        switch self {
        case .me, .getBookings, .createBooking:
            return .bearer
        default:
            return nil
        }
    }
}
