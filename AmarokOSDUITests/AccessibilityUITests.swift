import XCTest

@MainActor
final class AccessibilityUITests: AmarokOSDStateUITestCase {
    func testReduceTransparencyKeepsControlsVisible() {
        launchApp(scenario: "-SimulatedReduceTransparency")

        XCTAssertTrue(featureRow("brightness", in: app).waitForExistence(timeout: 5))
        XCTAssertTrue(app.sliders["feature-value-slider-brightness"].exists)
        saveScreenshot(of: app, named: "accessibility-reduced-transparency")
    }

    func testIncreasedContrastKeepsControlsVisible() {
        launchApp(scenario: "-SimulatedIncreaseContrast")

        XCTAssertTrue(featureRow("brightness", in: app).waitForExistence(timeout: 5))
        saveScreenshot(of: app, named: "accessibility-increased-contrast")
    }

    func testInlineControlValuesAreExposedToAccessibility() {
        launchApp()

        let readout = app.descendants(matching: .any)["feature-value-text-brightness"].firstMatch
        XCTAssertTrue(readout.waitForExistence(timeout: 5))
        XCTAssertEqual(readout.value as? String, "25 / 100")
        XCTAssertTrue(featureRow("adaptive-sync", in: app).exists)
        saveScreenshot(of: app, named: "accessibility-values")
    }

    func testLargeTextKeepsPrimaryActionsReachable() {
        launchApp(scenario: "-SimulatedLargeText")

        let readButton = app.buttons["feature-read-brightness"]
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
