import ComposableArchitecture
import Kingfisher
import SwiftUI

struct ProductDetailView: View {
    let store: StoreOf<ProductDetailFeature>

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                KFImage(URL(string: store.product.imageURL))
                    .setProcessor(DownsamplingImageProcessor(size: CGSize(width: 1000, height: 280)))
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 280)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                Text(store.product.title)
                    .font(.title2.weight(.bold))

                Text(store.product.description)
                    .font(.body)
                    .foregroundStyle(.secondary)

                Divider()

                HStack(spacing: AppSpacing.sm) {
                    Label("\(store.product.estimatedHours) jam", systemImage: "clock")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Spacer()

                    Text(store.product.price, format: .currency(code: "IDR"))
                        .font(.title3.weight(.semibold))
                }

                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("Buat Booking")
                        .font(.headline)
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
                    .textFieldStyle(.roundedBorder)
                    Button("Book Sekarang") {
                        store.send(.createBookingTapped)
                    }
                    .buttonStyle(.borderedProminent)
                }

                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("Review")
                        .font(.headline)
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
                    Text(infoMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.lg)
        }
        .safeAreaPadding(.bottom, AppSpacing.md)
        .navigationTitle("Detail Service")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            store.send(.onAppear)
        }
    }
}
