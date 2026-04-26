import ComposableArchitecture
import SwiftUI

struct AppView: View {
    let store: StoreOf<AppFeature>
    var enableAutoLoad: Bool = true

    var body: some View {
        TabView(
            selection: Binding(
                get: { store.selectedTab },
                set: { store.send(.selectTab($0)) }
            )
        ) {
            DashboardView(
                store: store.scope(
                    state: \.home,
                    action: \.home
                ),
                enableAutoLoad: enableAutoLoad
            )
            .tabItem {
                Label("Home", systemImage: "house")
            }
            .tag(AppFeature.Tab.home)

            ServiceListView(
                store: store.scope(
                    state: \.services,
                    action: \.services
                ),
                enableAutoLoad: enableAutoLoad
            )
            .tabItem {
                Label("Services", systemImage: "wrench.and.screwdriver")
            }
            .tag(AppFeature.Tab.services)

            BookingsView(
                store: store.scope(
                    state: \.bookings,
                    action: \.bookings
                ),
                enableAutoLoad: enableAutoLoad
            )
            .tabItem {
                Label("Bookings", systemImage: "calendar.badge.clock")
            }
            .tag(AppFeature.Tab.bookings)

            AccountView(
                store: store.scope(
                    state: \.account,
                    action: \.account
                ),
                enableAutoLoad: enableAutoLoad
            )
            .tabItem {
                Label("Account", systemImage: "person.crop.circle")
            }
            .tag(AppFeature.Tab.account)
        }
    }
}

#Preview("App - Main Tabs") {
    let store = Store(initialState: AppFeature.State()) {
        AppFeature()
    }
    return AppView(store: store, enableAutoLoad: false)
}
