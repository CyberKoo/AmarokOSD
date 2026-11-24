import SwiftUI

struct WorkspaceColumnLayout {
    static let sidebarCollapseThreshold = 1_000.0

    static func visibility(for width: Double) -> NavigationSplitViewVisibility {
        usesCompactColumns(for: width) ? .doubleColumn : .all
    }

    static func crossedThreshold(from previousWidth: Double, to width: Double) -> Bool {
        guard previousWidth > 0 else { return true }
        return usesCompactColumns(for: previousWidth) != usesCompactColumns(for: width)
    }

    private static func usesCompactColumns(for width: Double) -> Bool {
        width < sidebarCollapseThreshold
    }
}
