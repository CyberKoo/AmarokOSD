import XCTest

@MainActor
extension XCTestCase {
    func clickMenuItem(named name: String, in app: XCUIApplication) {
        for menu in app.menuBars.firstMatch.menuBarItems.allElementsBoundByIndex {
            menu.click()
            let item = app.menuItems[name]
            if item.waitForExistence(timeout: 0.5) {
                item.click()
                return
            }
            menu.click()
        }
        XCTFail("找不到菜单命令 \(name)")
    }
}
