import Foundation

struct AppUser: Equatable, Decodable {
    let id: String
    let name: String
    let email: String
}
