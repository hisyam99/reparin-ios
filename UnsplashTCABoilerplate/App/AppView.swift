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
                    state: \.dashboard,
                    action: \.dashboard
                )
            )
            .tabItem {
                Label("Dashboard", systemImage: "square.grid.2x2")
            }
            .tag(AppFeature.Tab.dashboard)

            ProductListView(
                store: store.scope(
                    state: \.productList,
                    action: \.productList
                )
            )
            .tabItem {
                Label("Services", systemImage: "wrench.and.screwdriver")
            }
            .tag(AppFeature.Tab.services)
        }
    }
}
