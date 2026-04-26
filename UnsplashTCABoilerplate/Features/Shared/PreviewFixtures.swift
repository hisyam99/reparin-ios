import Foundation

enum PreviewFixtures {
    static let service = Service(
        id: UUID().uuidString,
        title: "Ganti LCD iPhone/Android",
        description: "Penggantian layar retak dengan sparepart kualitas original dan garansi servis 30 hari.",
        price: 350_000,
        estimatedHours: 3,
        categoryName: "Phone Repair",
        providerName: "FixNow Gadget Center",
        providerCity: "Jakarta"
    )

    static let service2 = Service(
        id: UUID().uuidString,
        title: "Cleaning + Thermal Paste Laptop",
        description: "Pembersihan menyeluruh fan dan penggantian thermal paste premium untuk suhu stabil.",
        price: 250_000,
        estimatedHours: 2,
        categoryName: "Laptop Service",
        providerName: "LaptopCare Studio",
        providerCity: "Bandung"
    )

    static let categories: [CategoryItem] = [
        .init(id: UUID().uuidString, name: "Phone Repair", description: "Perbaikan smartphone."),
        .init(id: UUID().uuidString, name: "Laptop Service", description: "Servis laptop dan notebook.")
    ]

    static let providers: [ProviderItem] = [
        .init(
            id: UUID().uuidString,
            businessName: "FixNow Gadget Center",
            bio: "Spesialis motherboard dan water damage.",
            phone: "081234567890",
            city: "Jakarta",
            address: "Jl. Sudirman No. 100"
        ),
        .init(
            id: UUID().uuidString,
            businessName: "LaptopCare Studio",
            bio: "Fokus thermal tuning.",
            phone: "081298765432",
            city: "Bandung",
            address: "Jl. Asia Afrika No. 45"
        )
    ]

    static let user = AppUser(id: UUID().uuidString, name: "Hisyam", email: "hisyam@mail.com")

    static let booking = BookingItem(
        id: UUID().uuidString,
        status: "requested",
        scheduledAt: "2026-05-01T10:00:00Z",
        customerNote: "Tolong cek baterai juga",
        quotedPrice: 350_000,
        service: service
    )

    static let review = ReviewItem(
        id: UUID().uuidString,
        bookingID: UUID().uuidString,
        serviceID: UUID().uuidString,
        userID: UUID().uuidString,
        rating: 5,
        comment: "Teknisi cepat dan hasil bagus.",
        createdAt: "2026-04-01T09:00:00Z"
    )
}
