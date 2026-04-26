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
                        Text("Gadget Service Marketplace")
                            .font(.title2.weight(.bold))
                        Text("Cari jasa service phone, laptop, gadget, dan device lain dalam satu aplikasi.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, AppSpacing.xs)
                }

                Section("Akun Customer") {
                    VStack(spacing: AppSpacing.sm) {
                        TextField(
                            "Nama",
                            text: Binding(
                                get: { store.name },
                                set: { store.send(.nameChanged($0)) }
                            )
                        )
                        .textFieldStyle(.roundedBorder)

                        TextField(
                            "Email",
                            text: Binding(
                                get: { store.email },
                                set: { store.send(.emailChanged($0)) }
                            )
                        )
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .textFieldStyle(.roundedBorder)

                        SecureField(
                            "Password",
                            text: Binding(
                                get: { store.password },
                                set: { store.send(.passwordChanged($0)) }
                            )
                        )
                        .textFieldStyle(.roundedBorder)

                        HStack {
                            Button("Register") {
                                store.send(.registerTapped)
                            }
                            .buttonStyle(.borderedProminent)
                            Button("Login") {
                                store.send(.loginTapped)
                            }
                            .buttonStyle(.bordered)
                            Button("Logout") {
                                store.send(.logoutTapped)
                            }
                            .buttonStyle(.bordered)
                        }

                        if let me = store.me {
                            Text("Login sebagai: \(me.name) (\(me.email))")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        if let authMessage = store.authMessage {
                            Text(authMessage)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(.vertical, AppSpacing.xxs)
                }

                Section("Overview") {
                    metricsCard
                }

                Section("Featured Services") {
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
                                    Text(product.subtitle)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                            }
                            .padding(.vertical, AppSpacing.xxs)
                        }
                    }
                }

                if !store.bookings.isEmpty {
                    Section("Booking Saya") {
                        ForEach(store.bookings.prefix(5)) { booking in
                            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                                Text(booking.service.title)
                                    .font(.headline)
                                Text("Status: \(booking.status)")
                                    .font(.subheadline)
                                Text("Jadwal: \(booking.scheduledAt)")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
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
