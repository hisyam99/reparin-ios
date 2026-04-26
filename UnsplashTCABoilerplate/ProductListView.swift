import ComposableArchitecture
import Kingfisher
import SwiftUI

struct ProductListView: View {
    let store: StoreOf<ProductListFeature>

    var body: some View {
        WithPerceptionTracking {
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
                                VStack(alignment: .leading, spacing: 10) {
                                    KFImage(URL(string: product.imageURL))
                                        .setProcessor(
                                            DownsamplingImageProcessor(
                                                size: CGSize(
                                                    width: 1024,
                                                    height: 200
                                                )
                                            )
                                        )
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
                                        .cornerRadius(8)

                                    Text(product.title)
                                        .font(.headline)
                                    Text(product.subtitle)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    Text(product.price, format: .currency(code: "USD"))
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.blue)
                                }
                            }
                            .padding(.vertical, 6)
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
                        VStack(spacing: 12) {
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
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                        .listRowSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
                .navigationTitle("Products")
                .task {
                    if store.products.isEmpty {
                        store.send(.fetchProducts)
                    }
                }
                .refreshable {
                    store.send(.refresh)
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
}

