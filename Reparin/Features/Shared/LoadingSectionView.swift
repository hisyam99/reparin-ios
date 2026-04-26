import SwiftUI

struct LoadingSectionView: View {
    let rows: Int

    var body: some View {
        ForEach(0..<rows, id: \.self) { _ in
            ServiceListLoadingView()
                .listRowSeparator(.hidden)
        }
    }
}

#Preview("Loading Section") {
    List {
        LoadingSectionView(rows: 3)
    }
    .listStyle(.plain)
}
