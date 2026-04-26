import Foundation

struct CategoryItem: Equatable, Identifiable, Decodable, Hashable {
    let id: String
    let name: String
    let description: String?
}
