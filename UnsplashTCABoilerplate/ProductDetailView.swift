import ComposableArchitecture
import Kingfisher
import SwiftUI

struct ProductDetailView: View {
    let store: StoreOf<ProductDetailFeature>

    var body: some View {
        WithPerceptionTracking {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    KFImage(URL(string: store.product.imageURL))
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 280)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 16))

                    Text(store.product.title)
                        .font(.title2.bold())

                    Text(store.product.subtitle)
                        .font(.body)
                        .foregroundStyle(.secondary)

                    Label("\(store.product.width)x\(store.product.height)", systemImage: "photo")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text(store.product.price, format: .currency(code: "USD"))
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.blue)
                }
                .padding()
            }
            .navigationTitle("Product Detail")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
