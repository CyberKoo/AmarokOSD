import AppKit
import SwiftUI

struct ToolbarSearchWidth: NSViewRepresentable {
    let maxWidth: CGFloat

    func makeNSView(context: Context) -> ToolbarSearchWidthView {
        ToolbarSearchWidthView(maxWidth: maxWidth)
    }

    func updateNSView(_ nsView: ToolbarSearchWidthView, context: Context) {
        nsView.maxWidth = maxWidth
        nsView.scheduleSearchWidthUpdate()
    }
}

final class ToolbarSearchWidthView: NSView {
    private static let constraintIdentifier = "amarok-toolbar-search-max-width"

    var maxWidth: CGFloat
    private var isUpdateScheduled = false

    init(maxWidth: CGFloat) {
        self.maxWidth = maxWidth
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard window != nil else { return }
        scheduleSearchWidthUpdate()
    }

    func scheduleSearchWidthUpdate() {
        guard !isUpdateScheduled else { return }
        isUpdateScheduled = true
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.isUpdateScheduled = false
            self.applySearchWidth()
        }
    }

    private func applySearchWidth() {
        guard let items = window?.toolbar?.items else { return }
        for case let searchItem as NSSearchToolbarItem in items {
            if searchItem.preferredWidthForSearchField != maxWidth {
                searchItem.preferredWidthForSearchField = maxWidth
            }
            let searchField = searchItem.searchField
            if let existing = searchField.constraints.first(where: { $0.identifier == Self.constraintIdentifier }) {
                if existing.constant != maxWidth {
                    existing.constant = maxWidth
                }
            } else {
                let constraint = searchField.widthAnchor.constraint(lessThanOrEqualToConstant: maxWidth)
                constraint.identifier = Self.constraintIdentifier
                constraint.priority = .defaultHigh
                constraint.isActive = true
            }
        }
    }
}

extension View {
    func toolbarSearchMaxWidth(_ width: CGFloat) -> some View {
        background {
            ToolbarSearchWidth(maxWidth: width)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}
