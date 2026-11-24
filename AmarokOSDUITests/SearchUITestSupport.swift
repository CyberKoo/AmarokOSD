import XCTest

@MainActor
extension XCTestCase {
    func visibleSearchField(in app: XCUIApplication) -> XCUIElement {
        let prompt = "搜索功能或地址"
        let searchField = app.searchFields[prompt]
        if searchField.waitForExistence(timeout: 1) {
            return searchField
        }

        let anySearchField = app.searchFields.firstMatch
        if anySearchField.exists {
            return anySearchField
        }

        let textField = app.textFields[prompt]
        if textField.exists {
            return textField
        }

        for title in ["Search", "搜索", "搜索功能"] {
            let button = app.buttons[title]
            if button.exists {
                button.click()
                break
            }
        }

        XCTAssertTrue(anySearchField.waitForExistence(timeout: 3))
        return anySearchField
    }
}
