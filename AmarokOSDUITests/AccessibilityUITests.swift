import XCTest

@MainActor
final class AccessibilityUITests: AmarokOSDStateUITestCase {
    func testReduceTransparencyKeepsSelectedRowsVisible() {
        launchApp(scenario: "-SimulatedReduceTransparency")

        let brightnessRow = featureRow("brightness", in: app)
        XCTAssertTrue(brightnessRow.waitForExistence(timeout: 5))
        XCTAssertEqual(brightnessRow.value as? String, "当前值 25")
        saveScreenshot(of: app, named: "accessibility-reduced-transparency")
    }

    func testIncreasedContrastKeepsSelectionVisible() {
        launchApp(scenario: "-SimulatedIncreaseContrast")

        XCTAssertTrue(featureRow("brightness", in: app).waitForExistence(timeout: 5))
        saveScreenshot(of: app, named: "accessibility-increased-contrast")
    }

    func testLongFeatureValueIsExposedToAccessibility() {
        launchApp()

        let adaptiveSyncRow = featureRow("adaptive-sync", in: app)
        XCTAssertTrue(adaptiveSyncRow.waitForExistence(timeout: 5))
        XCTAssertEqual(adaptiveSyncRow.value as? String, "当前值 关闭")
        saveScreenshot(of: app, named: "accessibility-values")
    }

    func testLargeTextKeepsPrimaryActionsReachable() {
        launchApp(scenario: "-SimulatedLargeText")

        let readButton = app.buttons["feature-read"]
        XCTAssertTrue(readButton.waitForExistence(timeout: 5))
        XCTAssertTrue(readButton.isHittable)
        revealSidebarIfNeeded(in: app)
        XCTAssertTrue(app.descendants(matching: .any)["category-inputAndAudio"].firstMatch.exists)
        saveScreenshot(of: app, named: "accessibility-large-text")
    }

    func testLightAppearance() {
        launchApp(scenario: "-SimulatedLightAppearance")
        revealSidebarIfNeeded(in: app)
        saveScreenshot(of: app, named: "accessibility-light-appearance")
    }

    func testDarkAppearance() {
        launchApp(scenario: "-SimulatedDarkAppearance")
        revealSidebarIfNeeded(in: app)
        XCTAssertTrue(app.buttons["display-info"].exists)
        saveScreenshot(of: app, named: "accessibility-dark-appearance")
    }

    func testAboutWindow() {
        launchApp()
        app.menuBars.firstMatch.menuBarItems["AmarokOSD"].click()
        app.menuItems["关于 AmarokOSD"].click()

        XCTAssertTrue(app.links["agon-ctl"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["提供 DDC/CI 通信支持"].exists)
        saveScreenshot(of: app, named: "accessibility-about")
        app.buttons["关闭"].click()
    }
}
