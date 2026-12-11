import XCTest

@MainActor
final class WorkspaceNavigationUITests: AmarokOSDStateUITestCase {
    func testSidebarAndGroupedStageCoexist() {
        launchApp()
        revealSidebarIfNeeded(in: app)

        XCTAssertTrue(app.descendants(matching: .any)["workspace-sidebar"].firstMatch.exists)
        XCTAssertTrue(app.descendants(matching: .any)["feature-stage"].firstMatch.exists)
        XCTAssertTrue(app.windows.firstMatch.title.contains("Simulated Display"))
        XCTAssertFalse(app.toolbars.firstMatch.descendants(matching: .any)["category-picture"].exists)
        saveScreenshot(of: app, named: "workspace-two-columns")
    }

    func testSidebarCanCollapseWhileKeepingStageAndDisplayHeaderUsable() {
        launchApp()
        revealSidebarIfNeeded(in: app)
        hideSidebarIfNeeded(in: app)

        XCTAssertTrue(app.descendants(matching: .any)["feature-stage"].firstMatch.exists)
        for identifier in [
            "stage-display-info",
            "feature-read-brightness",
            "feature-value-slider-brightness",
            "feature-decrement-brightness",
            "feature-increment-brightness"
        ] {
            XCTAssertTrue(app.descendants(matching: .any)[identifier].firstMatch.exists)
        }
        saveScreenshot(of: app, named: "workspace-sidebar-collapsed")

        revealSidebarIfNeeded(in: app)
        for identifier in ["picture", "gaming", "color", "inputAndAudio", "lighting", "panelCare"] {
            XCTAssertTrue(app.descendants(matching: .any)["category-\(identifier)"].firstMatch.exists)
        }
        XCTAssertFalse(app.descendants(matching: .any)["category-more"].exists)
        XCTAssertTrue(app.buttons["feature-read-brightness"].exists)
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

        XCTAssertTrue(app.buttons["feature-read-brightness"].waitForExistence(timeout: 15))
        XCTAssertEqual(categories.map(\.label), originalLabels)
        XCTAssertEqual(
            app.descendants(matching: .any)["feature-value-text-brightness"].firstMatch.value as? String,
            "25 / 100"
        )
        saveScreenshot(of: app, named: "workspace-slow-probe-stable")
    }
}
