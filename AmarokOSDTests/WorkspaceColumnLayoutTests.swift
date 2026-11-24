import SwiftUI
import Testing
@testable import AmarokOSD

struct WorkspaceColumnLayoutTests {
    @Test
    func compactWidthsUseContentAndDetail() {
        #expect(WorkspaceColumnLayout.visibility(for: 800) == .doubleColumn)
        #expect(WorkspaceColumnLayout.visibility(for: 999) == .doubleColumn)
    }

    @Test
    func wideWidthsUseAllColumns() {
        #expect(WorkspaceColumnLayout.visibility(for: 1_000) == .all)
        #expect(WorkspaceColumnLayout.visibility(for: 1_280) == .all)
    }

    @Test
    func onlyThresholdCrossingsRequestAutomaticChanges() {
        #expect(WorkspaceColumnLayout.crossedThreshold(from: 0, to: 800))
        #expect(!WorkspaceColumnLayout.crossedThreshold(from: 800, to: 900))
        #expect(!WorkspaceColumnLayout.crossedThreshold(from: 1_000, to: 1_200))
        #expect(WorkspaceColumnLayout.crossedThreshold(from: 999, to: 1_000))
        #expect(WorkspaceColumnLayout.crossedThreshold(from: 1_000, to: 999))
    }
}
