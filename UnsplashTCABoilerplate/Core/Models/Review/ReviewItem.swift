import Foundation

struct ReviewItem: Equatable, Identifiable, Decodable, Hashable {
    let id: String
    let bookingID: String
    let serviceID: String
    let userID: String
    let rating: Int
    let comment: String?
    let createdAt: String?
}
