import XCTest

@MainActor
extension XCTestCase {
    func clickMenuItem(named name: String, inMenu menuName: String, in app: XCUIApplication) {
        let menu = app.menuBars.firstMatch.menuBarItems[menuName]
        guard menu.waitForExistence(timeout: 3) else {
            XCTFail("找不到菜单 \(menuName)")
            return
        }
        menu.click()

        let item = app.menuItems[name]
        guard item.waitForExistence(timeout: 3) else {
            XCTFail("找不到菜单命令 \(name)")
            return
        }
        item.click()
    }
}
