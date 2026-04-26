import SwiftUI

struct ServiceListLoadingView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(height: 200)
                .cornerRadius(10)
                .shimmer()

            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 140, height: 16)
                .shimmer()
        }
        .padding(.vertical, AppSpacing.xs)
    }
}

#Preview("Service List Skeleton") {
    List {
        ServiceListLoadingView()
    }
    .listStyle(.plain)
}
