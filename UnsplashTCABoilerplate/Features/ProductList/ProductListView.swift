import ComposableArchitecture
import Kingfisher
import SwiftUI

struct ProductListView: View {
    let store: StoreOf<ProductListFeature>

    var body: some View {
        NavigationStack {
            List {
                Section("Filter") {
                    TextField(
                        "Cari jasa service",
                        text: Binding(
                            get: { store.searchQuery },
                            set: { store.send(.searchChanged($0)) }
                        )
                    )
                    .textFieldStyle(.roundedBorder)

                    TextField(
                        "Kota (contoh: Jakarta)",
                        text: Binding(
                            get: { store.cityFilter },
                            set: { store.send(.cityChanged($0)) }
                        )
                    )
                    .textFieldStyle(.roundedBorder)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: AppSpacing.xs) {
                            filterChip(
                                title: "Semua",
                                isSelected: store.selectedCategoryID == nil
                            ) {
                                store.send(.categorySelected(nil))
                            }
                            ForEach(store.categories) { category in
                                filterChip(
                                    title: category.name,
                                    isSelected: store.selectedCategoryID == category.id
                                ) {
                                    store.send(.categorySelected(category.id))
                                }
                            }
                        }
                        .padding(.vertical, AppSpacing.xxs)
                    }
                    Button("Terapkan Filter") {
                        store.send(.fetchProducts)
                    }
                    .buttonStyle(.borderedProminent)
                }

                switch store.phase {
                case .idle, .loading:
                    Section {
                        ForEach(0..<5, id: \.self) { _ in
                            ProductListLoadingView()
                                .listRowSeparator(.hidden)
                        }
                    }
                case .loaded:
                    Section("Layanan Tersedia") {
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
                                        .frame(height: 190)
                                        .clipped()
                                        .clipShape(RoundedRectangle(cornerRadius: 10))

                                    Text(product.title)
                                        .font(.headline)
                                    Text(product.subtitle)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                    HStack {
                                        Text(product.price, format: .currency(code: "IDR"))
                                            .font(.subheadline.weight(.semibold))
                                        Spacer()
                                        Label("\(product.estimatedHours) jam", systemImage: "clock")
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.vertical, AppSpacing.xs)
                            }
                            .listRowSeparator(.hidden)
                        }
                    }
                case let .failed(error):
                    Section {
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
            }
            .navigationTitle("Cari Jasa Service")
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

    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, AppSpacing.sm)
            .padding(.vertical, AppSpacing.xxs)
            .background(isSelected ? Color.accentColor : Color.gray.opacity(0.2))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(Capsule())
    }
}
