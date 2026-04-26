import Foundation

enum ServiceError: Error, Equatable, LocalizedError {
    case networkError(String)
    case decodingError(String)
    case unauthorized

    var errorDescription: String? {
        switch self {
        case let .networkError(message):
            return message
        case let .decodingError(message):
            return message
        case .unauthorized:
            return "Anda harus login terlebih dahulu."
        }
    }
}
