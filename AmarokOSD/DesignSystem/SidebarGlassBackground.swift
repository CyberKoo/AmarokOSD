import AppKit
import SwiftUI

struct SidebarGlassBackground: NSViewRepresentable {
    func makeNSView(context: Context) -> SidebarGlassEffectView {
        let view = SidebarGlassEffectView()
        view.material = .sidebar
        view.blendingMode = .behindWindow
        view.state = .followsWindowActiveState
        view.alphaValue = 0.72
        return view
    }

    func updateNSView(_ nsView: SidebarGlassEffectView, context: Context) {
        nsView.configureGlass()
    }
}

final class SidebarGlassEffectView: NSVisualEffectView {
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        configureGlass()
    }

    func configureGlass() {
        window?.isOpaque = false
        window?.backgroundColor = .clear

        guard #available(macOS 26.0, *) else { return }
        var ancestor = superview
        while let view = ancestor {
            if let glass = view as? NSGlassEffectView {
                glass.style = .clear
                glass.tintColor = nil
                glass.cornerRadius = 0
                return
            }
            ancestor = view.superview
        }
    }
}
