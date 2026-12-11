import AppKit
import SwiftUI

struct SidebarGlassBackground: NSViewRepresentable {
    func makeNSView(context: Context) -> SidebarGlassEffectView {
        let view = SidebarGlassEffectView()
        view.material = .sidebar
        view.blendingMode = .behindWindow
        view.state = .followsWindowActiveState
        return view
    }

    func updateNSView(_ nsView: SidebarGlassEffectView, context: Context) {}
}

final class SidebarGlassEffectView: NSVisualEffectView {
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        window?.isOpaque = false
        window?.backgroundColor = .clear
    }
}

extension View {
    @ViewBuilder
    func sidebarGlassBackground(reduceTransparency: Bool) -> some View {
        if #available(macOS 26.0, *) {
            self
        } else {
            background {
                Group {
                    if reduceTransparency {
                        AppTheme.pageBackground
                    } else {
                        SidebarGlassBackground()
                    }
                }
                .ignoresSafeArea()
            }
        }
    }
}
