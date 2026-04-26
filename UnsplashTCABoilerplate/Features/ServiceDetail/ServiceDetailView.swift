import ComposableArchitecture
import Kingfisher
import SwiftUI

struct ServiceDetailView: View {
    let store: StoreOf<ServiceDetailFeature>
    var enableAutoLoad: Bool = true

    var body: some View {
        List {
            Section {
                KFImage(URL(string: store.service.imageURL))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
            }

            Section("Informasi Layanan") {
                Text(store.service.title)
                    .font(.headline)
                Text(store.service.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                LabeledContent("Estimasi", value: "\(store.service.estimatedHours) jam")
                LabeledContent("Harga Dasar") {
                    Text(store.service.price, format: .currency(code: "IDR"))
                }
            }

            Section("Buat Booking") {
                DatePicker(
                    "Jadwal Service",
                    selection: Binding(
                        get: { store.bookingDate },
                        set: { store.send(.bookingDateChanged($0)) }
                    ),
                    displayedComponents: [.date, .hourAndMinute]
                )
                TextField(
                    "Catatan untuk teknisi",
                    text: Binding(
                        get: { store.customerNote },
                        set: { store.send(.customerNoteChanged($0)) }
                    )
                )
                Button("Book Sekarang") {
                    store.send(.createBookingTapped)
                }
                .buttonStyle(.borderedProminent)
            }

            Section("Review") {
                if store.isLoadingReviews {
                    ProgressView()
                } else if store.reviews.isEmpty {
                    Text("Belum ada review untuk layanan ini.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(store.reviews.prefix(5)) { review in
                        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                            Text("Rating: \(review.rating)/5")
                                .font(.subheadline.weight(.semibold))
                            Text(review.comment ?? "-")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, AppSpacing.xxs)
                    }
                }
            }

            if let infoMessage = store.infoMessage {
                Section {
                    Text(infoMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Detail Service")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            guard enableAutoLoad else { return }
            store.send(.onAppear)
        }
    }
}

#Preview("Service Detail - Loaded") {
    var state = ServiceDetailFeature.State(service: PreviewFixtures.service)
    state.reviews = [PreviewFixtures.review]

    let store = Store(initialState: state) {
        ServiceDetailFeature()
    }
    return NavigationStack {
        ServiceDetailView(store: store, enableAutoLoad: false)
    }
}
