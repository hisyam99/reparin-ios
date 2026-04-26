import ComposableArchitecture
import SwiftUI

struct BookingsView: View {
    let store: StoreOf<BookingsFeature>
    var enableAutoLoad: Bool = true

    var body: some View {
        NavigationStack {
            List {
                if store.phase == .loading {
                    LoadingSectionView(rows: 3)
                } else if store.items.isEmpty {
                    EmptyStateSectionView(
                        title: "Belum ada booking",
                        systemImage: "calendar.badge.exclamationmark",
                        description: "Lakukan booking dari halaman detail service."
                    )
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
            .task {
                guard enableAutoLoad else { return }
                store.send(.onAppear)
            }
            .refreshable { await store.send(.refresh).finish() }
        }
    }
}

#Preview("Bookings - Loaded") {
    var state = BookingsFeature.State()
    state.phase = .loaded
    state.items = [PreviewFixtures.booking]

    let store = Store(initialState: state) {
        BookingsFeature()
    }
    return BookingsView(store: store, enableAutoLoad: false)
}
