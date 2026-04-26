import SwiftUI

struct EmptyStateSectionView: View {
    let title: String
    let systemImage: String
    let description: String

    var body: some View {
        ContentUnavailableView(
            title,
            systemImage: systemImage,
            description: Text(description)
        )
        .listRowSeparator(.hidden)
    }
}

#Preview("Empty State") {
    List {
        EmptyStateSectionView(
            title: "Belum ada data",
            systemImage: "tray",
            description: "Data akan muncul setelah kamu menambahkan item."
        )
    }
    .listStyle(.insetGrouped)
}
