import ComposableArchitecture
import Kingfisher
import SwiftUI

struct DashboardView: View {
    let store: StoreOf<DashboardFeature>

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        Text("Welcome back")
                            .font(.title2.weight(.bold))
                        Text("Temukan visual terbaik untuk project kamu.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, AppSpacing.xs)
                }

                Section("Overview") {
                    metricsCard
                }

                Section("Featured Products") {
                    if store.phase == .loading {
                        ForEach(0..<2, id: \.self) { _ in
                            ProductListLoadingView()
                        }
                    } else {
                        ForEach(store.featuredProducts) { product in
                            HStack(spacing: AppSpacing.sm) {
                                KFImage(URL(string: product.imageURL))
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 72, height: 72)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))

                                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                                    Text(product.title)
                                        .font(.headline)
                                        .lineLimit(1)
                                    Text(product.price, format: .currency(code: "USD"))
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, AppSpacing.xxs)
                        }
                    }
                }
            }
            .navigationTitle("Dashboard")
            .listStyle(.insetGrouped)
            .task {
                store.send(.onAppear)
            }
        }
    }

    private var metricsCard: some View {
        HStack(spacing: AppSpacing.md) {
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
        .padding(.vertical, AppSpacing.xxs)
    }
}
