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

## Struktur File

Simpan file source pada target app:

- `UnsplashTCABoilerplateApp.swift`
- `AppFeature.swift`
- `AppView.swift`
- `DashboardFeature.swift`
- `DashboardView.swift`
- `PhotoListModel.swift`
- `PhotoListAPI.swift`
- `ProductDetailFeature.swift`
- `ProductDetailView.swift`
- `Moya+Async.swift`
- `PhotoListFeature.swift`
- `PhotoListView.swift`
- `PhotoListLoadingView.swift`
- `ShimmerViewModifier.swift`

## Catatan SwiftUI docs (via MCP sosumi)

Struktur navigasi disesuaikan dengan dokumentasi Apple terbaru untuk:

- `NavigationStack`
- `navigationDestination(for:destination:)`
- `refreshable(action:)`
