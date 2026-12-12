import XCTest

@MainActor
final class StatePagesUITests: AmarokOSDStateUITestCase {
    func testInitialProbeUsesSingleProgressPresentation() {
        launchApp(scenario: "-SimulatedSlowProbing", waitsForMainPage: false)

        XCTAssertTrue(app.staticTexts["正在检测功能"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.staticTexts["正在与显示器通信…"].exists)
        XCTAssertFalse(app.staticTexts["选择一项功能"].exists)
        saveScreenshot(of: app, named: "state-initial-probe")
    }

    func testNoSupportedFeaturesUsesWorkspaceState() {
        launchApp(scenario: "-SimulatedNoSupportedFeatures", waitsForMainPage: false)

        XCTAssertTrue(app.staticTexts["没有支持的功能"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.descendants(matching: .any)["no-supported-features-state"].firstMatch.exists)
        XCTAssertFalse(app.staticTexts["选择一项功能"].exists)
        XCTAssertFalse(app.buttons["feature-read-brightness"].exists)
        saveScreenshot(of: app, named: "state-no-supported-features")
    }

    func testNoDisplaysState() {
        launchApp(scenario: "-SimulatedNoDisplays", waitsForMainPage: false)

        XCTAssertTrue(app.staticTexts["未发现可控制的显示器"].waitForExistence(timeout: 10))
        saveScreenshot(of: app, named: "state-no-displays")
    }

    func testReadFailureState() {
        launchApp(scenario: "-SimulatedProbeFailure", waitsForMainPage: false)

        XCTAssertTrue(app.staticTexts["仿真探测失败"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["feature-read-brightness"].exists)
        saveScreenshot(of: app, named: "state-read-failure")
    }

    func testSearchEmptyStateHidesDetailPrompt() {
        launchApp(scenario: "-SimulatedSearchEmpty", waitsForMainPage: false)

        XCTAssertTrue(app.descendants(matching: .any)["search-empty-state"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["选择一项功能"].exists)
        saveScreenshot(of: app, named: "state-search-empty")
    }

    func testRefreshOverlayKeepsDisplayInfoAvailable() {
        launchApp(scenario: "-SimulatedSlowProbing")
        revealSidebarIfNeeded(in: app)

        app.buttons["display-refresh"].click()
        let status = app.descendants(matching: .any)["display-discovery-status"].firstMatch
        XCTAssertTrue(status.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["display-info"].exists)
        saveScreenshot(of: app, named: "state-refresh-overlay")
    }

    func testProbeCanBeCancelledFromMenu() {
        launchApp(scenario: "-SimulatedCancellableProbing", waitsForMainPage: false)
        XCTAssertTrue(app.buttons["probe-cancel"].waitForExistence(timeout: 10))

        clickMenuItem(named: "停止检测", inMenu: "显示", in: app)

        XCTAssertTrue(app.buttons["probe-all"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["probe-cancel"].exists)
    }
}
