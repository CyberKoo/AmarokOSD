import SwiftUI

struct DisplayDiscoveryStatus: View {
    let store: DisplayStore

    var body: some View {
        if store.isRefreshing {
            HStack(spacing: 7) {
                ProgressView()
                    .controlSize(.small)
                Text("正在刷新显示器…")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
            .transition(.opacity)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("display-discovery-status")
        }
    }
}

#Preview {
    let store = DisplayStore()
    store.isRefreshing = true
    return DisplayDiscoveryStatus(store: store)
        .frame(width: 220)
        .padding()
}
