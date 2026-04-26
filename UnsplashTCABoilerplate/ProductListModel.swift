import Foundation

struct Product: Equatable, Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let width: Int
    let height: Int
    let url: String
    let imageURL: String
    let price: Double

    enum CodingKeys: String, CodingKey {
        case id
        case title = "author"
        case width
        case height
        case url
        case imageURL = "download_url"
    }

    init(id: String, title: String, subtitle: String, width: Int, height: Int, url: String, imageURL: String, price: Double) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.width = width
        self.height = height
        self.url = url
        self.imageURL = imageURL
        self.price = price
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let id = try container.decode(String.self, forKey: .id)
        let title = try container.decode(String.self, forKey: .title)
        let width = try container.decode(Int.self, forKey: .width)
        let height = try container.decode(Int.self, forKey: .height)
        let url = try container.decode(String.self, forKey: .url)
        let imageURL = try container.decode(String.self, forKey: .imageURL)
        let subtitle = "Premium stock photo by \(title)"
        let price = Double((Int(id) ?? 1) % 45 + 5) + 0.99
        self.init(
            id: id,
            title: title,
            subtitle: subtitle,
            width: width,
            height: height,
            url: url,
            imageURL: imageURL,
            price: price
        )
    }
}

enum ProductError: Error, Equatable, LocalizedError {
    case networkError(String)
    case decodingError(String)

    var errorDescription: String? {
        switch self {
        case let .networkError(message):
            return message
        case let .decodingError(message):
            return message
        }
    }
}
