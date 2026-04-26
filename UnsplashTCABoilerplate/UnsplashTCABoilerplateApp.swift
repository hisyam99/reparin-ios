import ComposableArchitecture
import Moya
import SwiftUI

@main
struct UnsplashTCABoilerplateApp: App {
    var body: some Scene {
        WindowGroup {
            AppView(
                store: Store(
                    initialState: AppFeature.State()
                ) {
                    AppFeature(
                        provider: MoyaProvider<ProductAPI>(
                            plugins: [
                                NetworkLoggerPlugin(configuration: .init(logOptions: .verbose))
                            ]
                        )
                    )
                }
            )
        }
    }
}
