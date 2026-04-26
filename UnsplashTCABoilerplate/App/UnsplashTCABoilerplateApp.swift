import ComposableArchitecture
import SwiftUI

@main
struct UnsplashTCABoilerplateApp: App {
    var body: some Scene {
        WindowGroup {
            AppView(
                store: Store(
                    initialState: AppFeature.State()
                ) {
                    AppFeature()
                }
            )
        }
    }
}
