import XCTest

final class NavigationUITest: BaseUITest {

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()

        login()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    func testNavigationSwitching() throws {
        let chatsTabPredicate = NSPredicate(format: "label == %@", "Chats")
        let chatsTabButton = app.buttons.matching(chatsTabPredicate).firstMatch
        XCTAssertTrue(chatsTabButton.waitForExistence(timeout: 10))
        chatsTabButton.tap()
        let chatPage = app.staticTexts["Chats"]
        XCTAssertTrue(chatPage.waitForExistence(timeout: 10), "Chats screen should be visible")

        let generalChannel = app.buttons["generalChannel"]
        XCTAssertTrue(generalChannel.waitForExistence(timeout: 15), "General channel should exist")
        generalChannel.tap()

        let groupChatViewElement = app.staticTexts["Forum"]
        XCTAssertTrue(groupChatViewElement.waitForExistence(timeout: 15), "GroupChatView should appear after tapping general channel")

        // Click again on chats
        chatsTabButton.tap()
        XCTAssertTrue(chatPage.waitForExistence(timeout: 10), "Chats screen should be visible")

        // Go back to home
        let homeTabPredicate = NSPredicate(format: "label == %@", "Home")
        let homeTabButton = app.buttons.matching(homeTabPredicate).firstMatch
        XCTAssertTrue(homeTabButton.waitForExistence(timeout: 10))
        homeTabButton.tap()
        let homePage = app.staticTexts["Home"]
        XCTAssertTrue(homePage.waitForExistence(timeout: 10), "Home screen should be visible")
    }
}
