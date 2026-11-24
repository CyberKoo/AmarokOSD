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

    func testFeatureSelectionChangesDetail() {
        launchApp()

        let contrastRow = featureRow("contrast", in: app)
        XCTAssertTrue(contrastRow.waitForExistence(timeout: 5))
        contrastRow.click()

        XCTAssertTrue(app.staticTexts["contrast · DDC 0x12"].waitForExistence(timeout: 3))
    }

    func testNamedValueSelectionEnablesApplyAndReadsBack() {
        launchApp(scenario: "-SimulatedIncreaseContrast")
        selectCategory("gaming", in: app)

        let gammaRow = featureRow("gamma", in: app)
        XCTAssertTrue(gammaRow.waitForExistence(timeout: 5))
        gammaRow.click()

        let option = app.buttons["Gamma 2"]
        XCTAssertTrue(option.waitForExistence(timeout: 3))
        option.click()

        XCTAssertTrue(option.isSelected)
        let applyButton = app.buttons["feature-apply"]
        XCTAssertTrue(applyButton.isEnabled)
        saveScreenshot(of: app, named: "selection-named-value")

        applyButton.click()
        let disabledExpectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "enabled == false"),
            object: applyButton
        )
        XCTAssertEqual(XCTWaiter.wait(for: [disabledExpectation], timeout: 5), .completed)
        XCTAssertEqual(gammaRow.value as? String, "当前值 Gamma 2")
    }
}
