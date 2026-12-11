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
        XCTAssertTrue(app.buttons["feature-read-brightness"].waitForExistence(timeout: 10))
    }

    override func tearDown() async throws {
        app.terminate()
        app = nil
    }

    func testMainPageShowsDisplayAndGroupedPictureControls() {
        revealSidebarIfNeeded(in: app)

        XCTAssertTrue(app.staticTexts["显示器"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["display-picker"].firstMatch.exists)
        XCTAssertTrue(app.buttons["display-refresh"].exists)
        XCTAssertTrue(app.buttons["display-info"].exists)
        XCTAssertTrue(featureRow("brightness", in: app).exists)
        XCTAssertTrue(featureRow("contrast", in: app).exists)
        XCTAssertTrue(featureRow("adaptive-sync", in: app).exists)
        XCTAssertTrue(app.sliders["feature-value-slider-brightness"].exists)
        XCTAssertTrue(app.buttons["feature-increment-brightness"].exists)
        XCTAssertFalse(app.buttons["feature-apply"].exists)
        saveScreenshot(of: app, named: "main-grouped-workspace")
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
        XCTAssertTrue(app.buttons["feature-read-brightness"].waitForExistence(timeout: 10))
    }

    func testRefreshCommandIsAvailableInMenu() {
        clickMenuItem(named: "刷新显示器", inMenu: "显示", in: app)
        revealSidebarIfNeeded(in: app)
        XCTAssertTrue(app.buttons["display-info"].waitForExistence(timeout: 10))
        XCTAssertTrue(featureRow("brightness", in: app).waitForExistence(timeout: 10))
    }

    func testCategoryNavigationShowsGamingControlsDirectly() {
        selectCategory("gaming", in: app)

        let gammaRow = featureRow("gamma", in: app)
        XCTAssertTrue(gammaRow.waitForExistence(timeout: 5))
        XCTAssertEqual(gammaRow.label, "Gamma")
        XCTAssertEqual(gammaRow.value as? String, "DDC 0x32")
        XCTAssertTrue(app.buttons["feature-read-gamma"].exists)
    }

    func testMultiFeatureDraftResetApplyAndReadBack() {
        let applyButton = app.buttons["feature-apply"]
        let resetButton = app.buttons["feature-reset"]
        let readout = app.descendants(matching: .any)["feature-value-text-brightness"].firstMatch
        XCTAssertFalse(applyButton.exists)
        XCTAssertFalse(resetButton.exists)

        app.buttons["feature-increment-brightness"].click()
        app.buttons["feature-increment-contrast"].click()
        XCTAssertTrue(app.staticTexts["已修改 2 项"].waitForExistence(timeout: 3))
        XCTAssertTrue(applyButton.waitForExistence(timeout: 3))
        XCTAssertTrue(resetButton.exists)

        resetButton.click()
        let resetExpectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "value == %@", "25 / 100"),
            object: readout
        )
        XCTAssertEqual(XCTWaiter.wait(for: [resetExpectation], timeout: 3), .completed)
        XCTAssertFalse(applyButton.exists)

        app.buttons["feature-increment-brightness"].click()
        let incrementedExpectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "value == %@", "26 / 100"),
            object: readout
        )
        XCTAssertEqual(XCTWaiter.wait(for: [incrementedExpectation], timeout: 3), .completed)
        XCTAssertTrue(applyButton.waitForExistence(timeout: 3))

        applyButton.click()
        let dismissedExpectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "exists == false"),
            object: applyButton
        )
        XCTAssertEqual(XCTWaiter.wait(for: [dismissedExpectation], timeout: 5), .completed)

        app.buttons["feature-read-brightness"].click()
        XCTAssertEqual(readout.value as? String, "26 / 100")
    }
}
