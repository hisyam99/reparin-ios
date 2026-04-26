import ComposableArchitecture
import Kingfisher
import SwiftUI

struct ProductListView: View {
    let store: StoreOf<ProductListFeature>

    var body: some View {
        NavigationStack {
            List {
                switch store.phase {
                case .idle, .loading:
                    ForEach(0..<5, id: \.self) { _ in
                        ProductListLoadingView()
                            .listRowSeparator(.hidden)
                    }

                case .loaded:
                    ForEach(store.products) { product in
                        NavigationLink(value: product) {
                            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                                KFImage(URL(string: product.imageURL))
                                    .setProcessor(DownsamplingImageProcessor(size: CGSize(width: 1024, height: 200)))
                                    .resizable()
                                    .fade(duration: 0.25)
                                    .placeholder {
                                        Rectangle()
                                            .fill(Color.gray.opacity(0.3))
                                            .frame(height: 200)
                                            .cornerRadius(8)
                                            .shimmer()
                                    }
                                    .cancelOnDisappear(true)
                                    .aspectRatio(contentMode: .fill)
                                    .frame(height: 200)
                                    .clipped()
                                    .clipShape(RoundedRectangle(cornerRadius: 10))

                                Text(product.title)
                                    .font(.headline)
                                Text(product.subtitle)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                                Text(product.price, format: .currency(code: "USD"))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, AppSpacing.xs)
                        }
                        .listRowSeparator(.hidden)
                        .onAppear {
                            if product.id == store.products.last?.id {
                                store.send(.loadNextPage)
                            }
                        }
                    }

                    if store.isPaginating {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                        .listRowSeparator(.hidden)
                    }

                case let .failed(error):
                    VStack(spacing: AppSpacing.sm) {
                        Text("Oops, terjadi error.")
                            .font(.headline)
                        Text(error)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                        Button("Coba Lagi") {
                            store.send(.fetchProducts)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(.vertical, AppSpacing.md)
                    .frame(maxWidth: .infinity)
                    .listRowSeparator(.hidden)
                }
            }
            .navigationTitle("Products")
            .listStyle(.plain)
            .task {
                if store.products.isEmpty {
                    store.send(.fetchProducts)
                }
            }
            .refreshable {
                await store.send(.refresh).finish()
            }
            .navigationDestination(for: Product.self) { product in
                ProductDetailView(
                    store: Store(initialState: ProductDetailFeature.State(product: product)) {
                        ProductDetailFeature()
                    }
                )
            }
        }
    }
}
