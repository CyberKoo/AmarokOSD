import AppKit
import SwiftUI

struct OverlayScroller: NSViewRepresentable {
    func makeNSView(context: Context) -> OverlayScrollerView {
        OverlayScrollerView()
    }

    func updateNSView(_ nsView: OverlayScrollerView, context: Context) {
        nsView.scheduleOverlayStyleUpdate()
    }
}

final class OverlayScrollerView: NSView {
    private var isObservingStyleChanges = false
    private var isUpdateScheduled = false

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }

    override func viewDidMoveToSuperview() {
        super.viewDidMoveToSuperview()
        if superview != nil {
            scheduleOverlayStyleUpdate()
        }
    }

    override func viewWillMove(toWindow newWindow: NSWindow?) {
        if newWindow == nil, isObservingStyleChanges {
            NotificationCenter.default.removeObserver(
                self,
                name: NSScroller.preferredScrollerStyleDidChangeNotification,
                object: nil
            )
            isObservingStyleChanges = false
        }
        super.viewWillMove(toWindow: newWindow)
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard window != nil else { return }

        if !isObservingStyleChanges {
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(handlePreferredScrollerStyleDidChange),
                name: NSScroller.preferredScrollerStyleDidChangeNotification,
                object: nil
            )
            isObservingStyleChanges = true
        }

        scheduleOverlayStyleUpdate()
    }

    func scheduleOverlayStyleUpdate() {
        guard !isUpdateScheduled else { return }
        isUpdateScheduled = true
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.isUpdateScheduled = false
            self.applyOverlayStyle()
        }
    }

    private func applyOverlayStyle() {
        guard window != nil,
              let scrollView = enclosingScrollView,
              scrollView.scrollerStyle != .overlay else {
            return
        }
        scrollView.scrollerStyle = .overlay
    }

    @objc
    private func handlePreferredScrollerStyleDidChange() {
        scheduleOverlayStyleUpdate()
    }
}

extension View {
    /// Forces the enclosing macOS `ScrollView` to use overlay scrollbars so appearing
    /// indicators never reserve gutter width or squeeze content.
    func enclosingOverlayScrollIndicators() -> some View {
        background {
            OverlayScroller()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}
