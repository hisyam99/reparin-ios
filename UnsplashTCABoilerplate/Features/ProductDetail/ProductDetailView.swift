import ComposableArchitecture
import Kingfisher
import SwiftUI

struct ProductDetailView: View {
    let store: StoreOf<ProductDetailFeature>

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                KFImage(URL(string: store.product.imageURL))
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 280)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                Text(store.product.title)
                    .font(.title2.weight(.bold))

                Text(store.product.subtitle)
                    .font(.body)
                    .foregroundStyle(.secondary)

                Divider()

                HStack(spacing: AppSpacing.sm) {
                    Label("\(store.product.width)x\(store.product.height)", systemImage: "photo")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Spacer()

                    Text(store.product.price, format: .currency(code: "USD"))
                        .font(.title3.weight(.semibold))
                }
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.lg)
        }
        .safeAreaPadding(.bottom, AppSpacing.md)
        .navigationTitle("Product Detail")
        .navigationBarTitleDisplayMode(.inline)
    }
}
