import XCTest

@MainActor
extension XCTestCase {
    func featureRow(_ name: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)["feature-row-\(name)"].firstMatch
    }

    func selectCategory(_ identifier: String, in app: XCUIApplication) {
        revealSidebarIfNeeded(in: app)
        let category = app.descendants(matching: .any)["category-\(identifier)"].firstMatch
        XCTAssertTrue(category.waitForExistence(timeout: 3))
        category.click()
    }
}
