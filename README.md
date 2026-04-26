# Unsplash TCA Product App (SwiftUI Latest)

Boilerplate SwiftUI app dengan arsitektur multi page:

- Dashboard page
- Product list page (pagination + pull-to-refresh)
- Product detail page
- The Composable Architecture (TCA), Moya, dan Kingfisher

## Minimum Requirement

- Xcode 16+
- Swift 5.9+
- iOS 16+ (pakai `NavigationStack` + `navigationDestination`)

## Swift Package Dependencies

Tambahkan package berikut di Xcode (`File > Add Package Dependencies...`):

- `https://github.com/pointfreeco/swift-composable-architecture`
- `https://github.com/Moya/Moya`
- `https://github.com/onevcat/Kingfisher`

## Struktur Folder (Modern)

Simpan file source pada target app dengan grouping berikut:

- `App/UnsplashTCABoilerplateApp.swift`
- `App/AppFeature.swift`
- `App/AppView.swift`
- `Features/Dashboard/DashboardFeature.swift`
- `Features/Dashboard/DashboardView.swift`
- `Features/ProductList/ProductListFeature.swift`
- `Features/ProductList/ProductListView.swift`
- `Features/ProductList/ProductListLoadingView.swift`
- `Features/ProductDetail/ProductDetailFeature.swift`
- `Features/ProductDetail/ProductDetailView.swift`
- `Core/Models/Product.swift`
- `Core/Networking/ProductListAPI.swift`
- `Core/Networking/ProductClient.swift`
- `Core/Networking/MoyaProvider+Async.swift`
- `Shared/UI/ShimmerViewModifier.swift`

## Catatan SwiftUI docs (via MCP sosumi)

Struktur navigasi disesuaikan dengan dokumentasi Apple terbaru untuk:

- `NavigationStack`
- `navigationDestination(for:destination:)`
- `refreshable(action:)`
