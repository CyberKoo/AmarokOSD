import XCTest

@MainActor
extension XCTestCase {
    func revealSidebarIfNeeded(in app: XCUIApplication) {
        let sidebar = app.descendants(matching: .any)["workspace-sidebar"].firstMatch
        guard !sidebar.exists || !sidebar.isHittable else { return }
        clickSystemSidebarToggle(in: app)
        XCTAssertTrue(sidebar.waitForExistence(timeout: 3))
    }

    func hideSidebarIfNeeded(in app: XCUIApplication) {
        let sidebar = app.descendants(matching: .any)["workspace-sidebar"].firstMatch
        guard sidebar.exists && sidebar.isHittable else { return }
        clickSystemSidebarToggle(in: app)
        let hiddenExpectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "exists == false OR hittable == false"),
            object: sidebar
        )
        XCTAssertEqual(XCTWaiter.wait(for: [hiddenExpectation], timeout: 3), .completed)
    }

    private func clickSystemSidebarToggle(in app: XCUIApplication) {
        for label in ["显示边栏", "隐藏边栏", "显示侧栏", "隐藏侧栏", "Show Sidebar", "Hide Sidebar"] {
            let toggle = app.buttons[label]
            if toggle.exists {
                toggle.click()
                return
            }
        }
        XCTFail("找不到系统侧栏切换按钮")
    }
}
