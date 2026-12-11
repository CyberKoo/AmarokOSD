import XCTest

@MainActor
final class SearchLayoutUITests: AmarokOSDStateUITestCase {
    func testInjectedSearchShowsNativeResultsWithoutTyping() {
        launchApp(scenario: "-SimulatedSearchGamma")

        let searchField = visibleSearchField(in: app)
        XCTAssertEqual(searchField.value as? String, "gamma")
        XCTAssertTrue(app.staticTexts["搜索结果"].waitForExistence(timeout: 3))
        XCTAssertTrue(featureRow("gamma", in: app).waitForExistence(timeout: 3))
        XCTAssertFalse(featureRow("brightness", in: app).exists)
        XCTAssertTrue(app.staticTexts["Gamma"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["feature-search-close"].exists)
        XCTAssertFalse(app.buttons["feature-search-button"].exists)
        saveScreenshot(of: app, named: "search-native-results")
    }

    func testCategorySelectionExitsSearch() {
        launchApp(scenario: "-SimulatedSearchGamma")
        XCTAssertTrue(app.staticTexts["搜索结果"].waitForExistence(timeout: 3))

        selectCategory("gaming", in: app)

        let searchField = visibleSearchField(in: app)
        XCTAssertTrue(featureRow("gamma", in: app).waitForExistence(timeout: 3))
        XCTAssertEqual(searchField.value as? String, "")
        saveScreenshot(of: app, named: "search-category-exits-search")
    }

    func testSearchMenuCommandPresentsNativeSearch() {
        launchApp()
        clickMenuItem(named: "搜索功能", inMenu: "编辑", in: app)
        XCTAssertTrue(visibleSearchField(in: app).waitForExistence(timeout: 3))
    }
}
