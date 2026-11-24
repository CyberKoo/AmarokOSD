import XCTest

@MainActor
final class WorkspaceNavigationUITests: AmarokOSDStateUITestCase {
    func testSidebarListAndDetailCoexistWithoutToolbarCategories() {
        launchApp()
        revealSidebarIfNeeded(in: app)

        XCTAssertTrue(app.descendants(matching: .any)["workspace-sidebar"].firstMatch.exists)
        XCTAssertTrue(app.descendants(matching: .any)["feature-list"].firstMatch.exists)
        XCTAssertTrue(app.descendants(matching: .any)["feature-detail"].firstMatch.exists)
        XCTAssertTrue(app.windows.firstMatch.title.contains("Simulated Display"))
        XCTAssertFalse(app.toolbars.firstMatch.descendants(matching: .any)["category-picture"].exists)
        saveScreenshot(of: app, named: "workspace-three-columns")
    }

    func testSidebarCanCollapseWithoutHidingListOrDetail() {
        launchApp()
        revealSidebarIfNeeded(in: app)
        hideSidebarIfNeeded(in: app)

        XCTAssertTrue(app.descendants(matching: .any)["feature-list"].firstMatch.exists)
        XCTAssertTrue(app.descendants(matching: .any)["feature-detail"].firstMatch.exists)
        for identifier in ["feature-read", "feature-value-slider", "feature-decrement", "feature-increment"] {
            XCTAssertTrue(app.descendants(matching: .any)[identifier].firstMatch.exists)
        }
        saveScreenshot(of: app, named: "workspace-sidebar-collapsed")

        revealSidebarIfNeeded(in: app)
        for identifier in ["picture", "gaming", "color", "inputAndAudio", "lighting", "panelCare"] {
            XCTAssertTrue(app.descendants(matching: .any)["category-\(identifier)"].firstMatch.exists)
        }
        XCTAssertFalse(app.descendants(matching: .any)["category-more"].exists)
        XCTAssertTrue(app.buttons["feature-read"].exists)
        saveScreenshot(of: app, named: "workspace-sidebar-expanded")
    }

    func testSlowProbeKeepsCategoriesAndSelectionStable() {
        launchApp(scenario: "-SimulatedSlowProbing", waitsForMainPage: false)
        XCTAssertTrue(app.staticTexts["正在探测功能"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.staticTexts["正在与显示器通信…"].exists)
        revealSidebarIfNeeded(in: app)

        let identifiers = ["picture", "gaming", "color", "inputAndAudio", "lighting", "panelCare"]
        let categories = identifiers.map { app.descendants(matching: .any)["category-\($0)"].firstMatch }
        for category in categories {
            XCTAssertTrue(category.waitForExistence(timeout: 10))
        }
        let originalLabels = categories.map(\.label)

        XCTAssertTrue(app.buttons["feature-read"].waitForExistence(timeout: 15))
        XCTAssertEqual(categories.map(\.label), originalLabels)
        XCTAssertEqual(featureRow("brightness", in: app).value as? String, "当前值 25")
        saveScreenshot(of: app, named: "workspace-slow-probe-stable")
    }
}
