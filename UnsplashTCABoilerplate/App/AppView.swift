import ComposableArchitecture
import SwiftUI

struct AppView: View {
    let store: StoreOf<AppFeature>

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
                )
            )
            .tabItem {
                Label("Home", systemImage: "house")
            }
            .tag(AppFeature.Tab.home)

            ProductListView(
                store: store.scope(
                    state: \.services,
                    action: \.services
                )
            )
            .tabItem {
                Label("Services", systemImage: "wrench.and.screwdriver")
            }
            .tag(AppFeature.Tab.services)

            BookingsView(
                store: store.scope(
                    state: \.bookings,
                    action: \.bookings
                )
            )
            .tabItem {
                Label("Bookings", systemImage: "calendar.badge.clock")
            }
            .tag(AppFeature.Tab.bookings)

            AccountView(
                store: store.scope(
                    state: \.account,
                    action: \.account
                )
            )
            .tabItem {
                Label("Account", systemImage: "person.crop.circle")
            }
            .tag(AppFeature.Tab.account)
        }
    }
}
