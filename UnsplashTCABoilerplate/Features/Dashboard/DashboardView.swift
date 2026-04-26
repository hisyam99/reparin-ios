import ComposableArchitecture
import Kingfisher
import SwiftUI

struct DashboardView: View {
    let store: StoreOf<DashboardFeature>
    var enableAutoLoad: Bool = true

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        Text("Gadget Service Marketplace")
                            .font(.title2.weight(.bold))
                        Text("Cari jasa service phone, laptop, gadget, dan device lain dalam satu aplikasi.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, AppSpacing.xs)
                }

                Section("Overview") {
                    metricsCard
                }

                Section("Featured Services") {
                    if store.phase == .loading {
                        ForEach(0..<2, id: \.self) { _ in
                            ServiceListLoadingView()
                        }
                    } else {
                        ForEach(store.featuredProducts) { service in
                            HStack(spacing: AppSpacing.sm) {
                                KFImage(URL(string: service.imageURL))
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 72, height: 72)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))

                                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                                    Text(service.title)
                                        .font(.headline)
                                        .lineLimit(1)
                                    Text(service.subtitle)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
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
                guard enableAutoLoad else { return }
                store.send(.onAppear)
            }
        }
    }

    private var metricsCard: some View {
        HStack(spacing: AppSpacing.md) {
            dashboardMetric(title: "Services", value: "\(store.featuredProducts.count)")
            dashboardMetric(title: "Categories", value: "\(store.categories.count)")
            dashboardMetric(title: "Providers", value: "\(store.providers.count)")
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

#Preview("Dashboard - Loaded") {
    var state = DashboardFeature.State()
    state.phase = .loaded
    state.featuredProducts = [PreviewFixtures.service, PreviewFixtures.service2]
    state.categories = PreviewFixtures.categories
    state.providers = PreviewFixtures.providers

    let store = Store(initialState: state) {
        DashboardFeature()
    }
    return DashboardView(store: store, enableAutoLoad: false)
}
