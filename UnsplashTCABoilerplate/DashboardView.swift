import ComposableArchitecture
import Kingfisher
import SwiftUI

struct DashboardView: View {
    let store: StoreOf<DashboardFeature>

    var body: some View {
        WithPerceptionTracking {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Welcome back")
                            .font(.title2.bold())
                        Text("Temukan visual terbaik untuk project kamu.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        metricsCard

                        Text("Featured Products")
                            .font(.headline)

                        if store.phase == .loading {
                            ForEach(0..<2, id: \.self) { _ in
                                ProductListLoadingView()
                            }
                        } else {
                            ForEach(store.featuredProducts) { product in
                                HStack(spacing: 12) {
                                    KFImage(URL(string: product.imageURL))
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 80, height: 80)
                                        .clipShape(RoundedRectangle(cornerRadius: 10))

                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(product.title)
                                            .font(.headline)
                                        Text(product.price, format: .currency(code: "USD"))
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(.blue)
                                    }

                                    Spacer()
                                }
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(Color(.secondarySystemBackground))
                                )
                            }
                        }
                    }
                    .padding()
                }
                .navigationTitle("Dashboard")
                .task {
                    store.send(.onAppear)
                }
            }
        }
    }

    private var metricsCard: some View {
        HStack(spacing: 12) {
            dashboardMetric(title: "Products", value: "\(store.featuredProducts.count)")
            dashboardMetric(title: "Category", value: "Visual")
            dashboardMetric(title: "Status", value: store.phase == .loaded ? "Online" : "Syncing")
        }
    }

    private func dashboardMetric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
        )
    }
}
