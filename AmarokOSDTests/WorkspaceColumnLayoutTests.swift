import SwiftUI
import Testing
@testable import AmarokOSD

struct WorkspaceColumnLayoutTests {
    @Test
    func compactWidthsCollapseSidebar() {
        #expect(WorkspaceColumnLayout.visibility(for: 800) == .detailOnly)
        #expect(WorkspaceColumnLayout.visibility(for: 859) == .detailOnly)
    }

    @Test
    func wideWidthsUseAllColumns() {
        #expect(WorkspaceColumnLayout.visibility(for: 860) == .all)
        #expect(WorkspaceColumnLayout.visibility(for: 1_280) == .all)
    }

    @Test
    func onlyThresholdCrossingsRequestAutomaticChanges() {
        #expect(WorkspaceColumnLayout.crossedThreshold(from: 0, to: 800))
        #expect(!WorkspaceColumnLayout.crossedThreshold(from: 800, to: 850))
        #expect(!WorkspaceColumnLayout.crossedThreshold(from: 860, to: 1_200))
        #expect(WorkspaceColumnLayout.crossedThreshold(from: 859, to: 860))
        #expect(WorkspaceColumnLayout.crossedThreshold(from: 860, to: 859))
    }
}
