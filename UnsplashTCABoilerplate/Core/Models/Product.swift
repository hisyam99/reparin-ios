import Foundation

struct Product: Equatable, Identifiable, Decodable, Hashable {
    let id: String
    let title: String
    let description: String
    let price: Double
    let estimatedHours: Int
    let categoryName: String
    let providerName: String
    let providerCity: String
    let imageURL: String

    var subtitle: String {
        "\(categoryName) • \(providerName) • \(providerCity)"
    }

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case price = "basePrice"
        case estimatedHours
        case category
        case provider
    }

    enum CategoryKeys: String, CodingKey {
        case name
    }

    enum ProviderKeys: String, CodingKey {
        case businessName
        case city
    }

    init(
        id: String,
        title: String,
        description: String,
        price: Double,
        estimatedHours: Int,
        categoryName: String,
        providerName: String,
        providerCity: String
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.price = price
        self.estimatedHours = estimatedHours
        self.categoryName = categoryName
        self.providerName = providerName
        self.providerCity = providerCity
        self.imageURL = "https://picsum.photos/seed/service-\(id)/900/500"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let id = try container.decode(String.self, forKey: .id)
        let title = try container.decode(String.self, forKey: .title)
        let description = try container.decode(String.self, forKey: .description)
        let price = try container.decode(Double.self, forKey: .price)
        let estimatedHours = try container.decode(Int.self, forKey: .estimatedHours)
        let category = try container.nestedContainer(keyedBy: CategoryKeys.self, forKey: .category)
        let provider = try container.nestedContainer(keyedBy: ProviderKeys.self, forKey: .provider)
        let categoryName = try category.decode(String.self, forKey: .name)
        let providerName = try provider.decode(String.self, forKey: .businessName)
        let providerCity = try provider.decode(String.self, forKey: .city)
        self.init(
            id: id,
            title: title,
            description: description,
            price: price,
            estimatedHours: estimatedHours,
            categoryName: categoryName,
            providerName: providerName,
            providerCity: providerCity
        )
    }
}

struct CategoryItem: Equatable, Identifiable, Decodable, Hashable {
    let id: String
    let name: String
    let description: String?
}

struct ProviderItem: Equatable, Identifiable, Decodable, Hashable {
    let id: String
    let businessName: String
    let bio: String?
    let phone: String
    let city: String
    let address: String
}

struct AppUser: Equatable, Decodable {
    let id: String
    let name: String
    let email: String
}

struct AuthResult: Equatable, Decodable {
    let token: String
    let user: AppUser
}

struct BookingItem: Equatable, Identifiable, Decodable, Hashable {
    let id: String
    let status: String
    let scheduledAt: String
    let customerNote: String?
    let quotedPrice: Double
    let service: Product
}

struct ReviewItem: Equatable, Identifiable, Decodable, Hashable {
    let id: String
    let bookingID: String
    let serviceID: String
    let userID: String
    let rating: Int
    let comment: String?
    let createdAt: String?
}

enum ProductError: Error, Equatable, LocalizedError {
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
