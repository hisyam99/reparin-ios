import Alamofire
import Foundation
@preconcurrency import Moya

enum BookingAPI {
    case getBookings
    case createBooking(serviceID: String, scheduledAtISO8601: String, customerNote: String?)
}

extension BookingAPI: TargetType {
    var baseURL: URL { URL(string: "http://127.0.0.1:8081")! }

    var path: String { "/api/v1/bookings" }

    var method: Moya.Method {
        switch self {
        case .getBookings:
            return .get
        case .createBooking:
            return .post
        }
    }

    var task: Task {
        switch self {
        case .getBookings:
            return .requestPlain
        case let .createBooking(serviceID, scheduledAtISO8601, customerNote):
            var params: [String: Any] = [
                "serviceID": serviceID,
                "scheduledAt": scheduledAtISO8601
            ]
            if let customerNote, !customerNote.isEmpty {
                params["customerNote"] = customerNote
            }
            return .requestParameters(parameters: params, encoding: JSONEncoding.default)
        }
    }

    var headers: [String: String]? {
        var headers: [String: String] = ["Content-Type": "application/json"]
        if let token = AuthTokenStore.shared.token, !token.isEmpty {
            headers["Authorization"] = "Bearer \(token)"
        }
        return headers
    }

    var sampleData: Data { Data() }
}
