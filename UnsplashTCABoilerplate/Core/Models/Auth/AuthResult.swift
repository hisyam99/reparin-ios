import Foundation

struct AuthResult: Equatable, Decodable {
    let token: String
    let user: AppUser
}
