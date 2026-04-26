import Foundation

struct ProviderItem: Equatable, Identifiable, Decodable, Hashable {
    let id: String
    let businessName: String
    let bio: String?
    let phone: String
    let city: String
    let address: String
}
