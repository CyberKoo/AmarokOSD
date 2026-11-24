import SwiftUI

struct WorkspaceStateContainer<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, minHeight: 220)
            .padding(AppTheme.pagePadding)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .accessibilityIdentifier("workspace-state")
    }
}

#if DEBUG
#Preview {
    WorkspaceStateContainer {
        ContentUnavailableView(
            "选择一项功能",
            systemImage: "slider.horizontal.3",
            description: Text("从功能列表选择要查看和调整的显示器设置")
        )
    }
}
#endif
