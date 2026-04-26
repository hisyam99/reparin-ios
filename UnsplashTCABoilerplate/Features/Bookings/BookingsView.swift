import ComposableArchitecture
import SwiftUI

struct BookingsView: View {
    let store: StoreOf<BookingsFeature>

    var body: some View {
        NavigationStack {
            List {
                if store.phase == .loading {
                    ForEach(0..<3, id: \.self) { _ in
                        ServiceListLoadingView()
                            .listRowSeparator(.hidden)
                    }
                } else if store.items.isEmpty {
                    ContentUnavailableView(
                        "Belum ada booking",
                        systemImage: "calendar.badge.exclamationmark",
                        description: Text("Lakukan booking dari halaman detail service.")
                    )
                    .listRowSeparator(.hidden)
                } else {
                    ForEach(store.items) { item in
                        VStack(alignment: .leading, spacing: AppSpacing.xs) {
                            Text(item.service.title)
                                .font(.headline)
                            Text(item.service.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                            HStack {
                                Label(item.status.capitalized, systemImage: "clock.badge.checkmark")
                                Spacer()
                                Text(item.quotedPrice, format: .currency(code: "IDR"))
                            }
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            Text("Jadwal: \(item.scheduledAt)")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, AppSpacing.xs)
                    }
                    .listRowSeparator(.hidden)
                }
            }
            .listStyle(.plain)
            .navigationTitle("My Bookings")
            .task { store.send(.onAppear) }
            .refreshable { await store.send(.refresh).finish() }
        }
    }
}
