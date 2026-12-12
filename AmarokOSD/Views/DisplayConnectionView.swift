import SwiftUI

struct DisplayConnectionView: View {
    let store: DisplayStore
    let onRefresh: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            if store.isRefreshing || !store.hasRefreshed {
                VStack(spacing: 16) {
                    IconBadge(systemName: "display", size: 68, showsBackground: true)
                    ProgressView()
                    Text("正在查找支持 DDC/CI 的外接显示器…")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            } else {
                VStack(spacing: 20) {
                    IconBadge(
                        systemName: "display.trianglebadge.exclamationmark",
                        size: 64,
                        showsBackground: true,
                        tint: .secondary
                    )

                    VStack(spacing: 6) {
                        Text("未发现可控制的显示器")
                            .font(.title2.weight(.semibold))
                        Text("请确认 AOC / AGON 外接显示器已连接并开启 DDC/CI。")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    SettingsCard {
                        checklistRow(icon: "power", text: "显示器已开机，且 Mac 正常输出画面")
                        Divider().opacity(0.45).padding(.leading, 42)
                        checklistRow(icon: "slider.horizontal.3", text: "已在显示器 OSD 菜单中开启 DDC/CI")
                        Divider().opacity(0.45).padding(.leading, 42)
                        checklistRow(icon: "cable.connector", text: "直接连接 Mac，部分转接器或扩展坞会阻断 DDC/CI 信号")
                    }
                    .frame(maxWidth: 420)

                    Button("重新查找", systemImage: "arrow.clockwise", action: onRefresh)
                        .liquidGlassButtonStyle(prominent: true)
                        .controlSize(.large)
                }
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.clear)
    }

    private func checklistRow(icon: String, text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.callout)
                .foregroundStyle(.secondary)
                .frame(width: 20)
            Text(text)
                .font(.callout)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }
}

#Preview("未发现显示器") {
    let store = DisplayStore()
    store.hasRefreshed = true
    return DisplayConnectionView(store: store, onRefresh: {})
        .frame(width: 800, height: 600)
        .background(AppBackground(showsAccents: true))
}

#Preview("正在查找") {
    let store = DisplayStore()
    store.isRefreshing = true
    return DisplayConnectionView(store: store, onRefresh: {})
        .frame(width: 800, height: 600)
        .background(AppBackground(showsAccents: true))
}
