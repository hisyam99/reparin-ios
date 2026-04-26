import SwiftUI

struct ErrorStateSectionView: View {
    let message: String
    let retryTitle: String
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            Text("Oops, terjadi error.")
                .font(.headline)
            Text(message)
                .foregroundStyle(.red)
                .multilineTextAlignment(.center)
            Button(retryTitle, action: onRetry)
                .buttonStyle(.borderedProminent)
        }
        .padding(.vertical, AppSpacing.md)
        .frame(maxWidth: .infinity)
        .listRowSeparator(.hidden)
    }
}

#Preview("Error State") {
    List {
        ErrorStateSectionView(
            message: "Tidak dapat terhubung ke server.",
            retryTitle: "Coba Lagi",
            onRetry: {}
        )
    }
    .listStyle(.plain)
}
