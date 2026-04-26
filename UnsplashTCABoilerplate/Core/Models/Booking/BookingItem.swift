import Foundation

struct BookingItem: Equatable, Identifiable, Decodable, Hashable {
    let id: String
    let status: String
    let scheduledAt: String
    let customerNote: String?
    let quotedPrice: Double
    let service: Service
}
