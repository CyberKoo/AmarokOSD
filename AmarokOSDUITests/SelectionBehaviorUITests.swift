import XCTest

@MainActor
final class SelectionBehaviorUITests: AmarokOSDStateUITestCase {
    func testDisplaySelectionUpdatesCurrentDisplay() {
        launchApp(scenario: "-SimulatedMultipleDisplays")
        revealSidebarIfNeeded(in: app)

        app.descendants(matching: .any)["display-picker"].firstMatch.click()
        let secondDisplay = app.descendants(matching: .any)["display-option-2"].firstMatch
        XCTAssertTrue(secondDisplay.waitForExistence(timeout: 3))
        secondDisplay.click()

        XCTAssertTrue(app.windows.firstMatch.title.contains("Second Simulated Display"))
        app.buttons["display-info"].click()
        XCTAssertTrue(app.staticTexts["IOService:/simulation/display-2"].waitForExistence(timeout: 3))
        saveScreenshot(of: app, named: "selection-multiple-displays")
    }

    func testMultiplePictureControlsAreDirectlyAdjustable() {
        launchApp()

        XCTAssertTrue(app.sliders["feature-value-slider-brightness"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.sliders["feature-value-slider-contrast"].exists)
        XCTAssertEqual(featureRow("contrast", in: app).value as? String, "DDC 0x12")
    }

    func testNamedValueSelectionShowsFloatingBarAndApplies() {
        launchApp(scenario: "-SimulatedIncreaseContrast")
        selectCategory("gaming", in: app)

        let option = app.buttons["Gamma 2"]
        XCTAssertTrue(option.waitForExistence(timeout: 5))
        option.click()

        XCTAssertTrue(option.isSelected)
        let applyButton = app.buttons["feature-apply"]
        XCTAssertTrue(applyButton.waitForExistence(timeout: 3))
        saveScreenshot(of: app, named: "selection-named-value")

        applyButton.click()
        let dismissedExpectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "exists == false"),
            object: applyButton
        )
        XCTAssertEqual(XCTWaiter.wait(for: [dismissedExpectation], timeout: 5), .completed)
        XCTAssertTrue(app.staticTexts["Gamma 2"].exists)
    }
}
