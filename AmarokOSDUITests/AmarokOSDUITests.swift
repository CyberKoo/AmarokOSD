import XCTest

@MainActor
final class AmarokOSDUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-SimulatedUI"]
        app.launch()

        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["feature-read"].waitForExistence(timeout: 10))
    }

    override func tearDown() async throws {
        app.terminate()
        app = nil
    }

    func testMainPageShowsDisplayAndBrightnessEditor() {
        revealSidebarIfNeeded(in: app)

        XCTAssertTrue(app.staticTexts["显示器"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["display-picker"].firstMatch.exists)
        XCTAssertTrue(app.buttons["display-refresh"].exists)
        XCTAssertTrue(app.buttons["display-info"].exists)
        XCTAssertTrue(featureRow("brightness", in: app).exists)
        XCTAssertTrue(app.sliders["feature-value-slider"].exists)
        XCTAssertTrue(app.buttons["feature-increment"].exists)
        XCTAssertFalse(app.buttons["feature-apply"].isEnabled)
        saveScreenshot(of: app, named: "main-three-column-workspace")
    }

    func testDisplayInformationPopover() {
        revealSidebarIfNeeded(in: app)
        app.buttons["display-info"].click()

        XCTAssertTrue(app.staticTexts["Simulated Display"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["厂商"].exists)
        XCTAssertTrue(app.staticTexts["1234"].exists)
        XCTAssertTrue(app.staticTexts["型号"].exists)
        XCTAssertTrue(app.staticTexts["5678"].exists)
        XCTAssertTrue(app.staticTexts["序列号"].exists)
        XCTAssertTrue(app.staticTexts["42"].exists)
        XCTAssertTrue(app.staticTexts["IOService:/simulation/display-1"].exists)
    }

    func testDisplayRefreshKeepsMainPageUsable() {
        revealSidebarIfNeeded(in: app)
        app.buttons["display-refresh"].click()

        XCTAssertTrue(app.buttons["display-info"].waitForExistence(timeout: 10))
        XCTAssertTrue(featureRow("brightness", in: app).waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["feature-read"].waitForExistence(timeout: 10))
    }

    func testRefreshCommandIsAvailableInMenu() {
        clickMenuItem(named: "刷新显示器", inMenu: "显示", in: app)
        revealSidebarIfNeeded(in: app)
        XCTAssertTrue(app.buttons["display-info"].waitForExistence(timeout: 10))
        XCTAssertTrue(featureRow("brightness", in: app).waitForExistence(timeout: 10))
    }

    func testCategoryAndFeatureNavigation() {
        selectCategory("gaming", in: app)

        let gammaRow = featureRow("gamma", in: app)
        XCTAssertTrue(gammaRow.waitForExistence(timeout: 5))
        gammaRow.click()

        XCTAssertTrue(app.staticTexts["Gamma"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["gamma · DDC 0x32"].exists)
        XCTAssertTrue(app.buttons["feature-read"].exists)
    }

    func testNumericEditCanBeAppliedAndReadBack() {
        let applyButton = app.buttons["feature-apply"]
        XCTAssertFalse(applyButton.isEnabled)

        app.buttons["feature-increment"].click()
        XCTAssertTrue(app.staticTexts["26"].waitForExistence(timeout: 3))
        XCTAssertTrue(applyButton.isEnabled)

        applyButton.click()
        let disabledExpectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "enabled == false"),
            object: applyButton
        )
        XCTAssertEqual(XCTWaiter.wait(for: [disabledExpectation], timeout: 5), .completed)
        XCTAssertTrue(app.staticTexts["已读取"].exists)

        app.buttons["feature-read"].click()
        XCTAssertTrue(app.staticTexts["26"].waitForExistence(timeout: 3))
    }
}
