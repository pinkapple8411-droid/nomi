import XCTest

final class FriendProfileUITest: BaseUITest {

    override func setUpWithError() throws {
        continueAfterFailure = false

        app = XCUIApplication()
        app.launch()

        login()

    }

    override func tearDownWithError() throws {
        app = nil
    }

    // Possible error: No other users in the app, so it can't find any users to see
    func testBlockUnblockOpenChat() throws {
        // First part: Opening the profile
        let facebookButton = app.buttons["tab_facebook_feature"]
        XCTAssertTrue(facebookButton.exists)
        facebookButton.tap()

        let appAdmin = app.staticTexts.matching(NSPredicate(format: "label == %@", "APP BEHEERDER")).firstMatch
        XCTAssertTrue(appAdmin.exists)
        appAdmin.tap()

        // Second part: blokkeren van ander
        let friendProfileOptionMenu = app.buttons["friendProfileOptionMenu"]
        XCTAssertTrue(friendProfileOptionMenu.exists)
        friendProfileOptionMenu.tap()

        /// Blokkeren is hardcoded, since NSLocalizedString can not be used in the tests
        let blockLabel = app.buttons.matching(NSPredicate(format: "label == %@", "Blokkeren")).firstMatch
        XCTAssertTrue(blockLabel.exists)
        blockLabel.tap()

        let blockedText = app.staticTexts["Blocked App"]
        XCTAssertTrue(blockedText.exists)

        let startChatWithFriendButton = app.staticTexts.matching(NSPredicate(format: "label == %@", "Chat met App")).firstMatch
        XCTAssertFalse(startChatWithFriendButton.exists)

        friendProfileOptionMenu.tap()

        /// Deblokkeren is hardcoded, since NSLocalizedString can not be used in the tests
        let deblockLabel = app.buttons.matching(NSPredicate(format: "label == %@", "Deblokkeren")).firstMatch
        XCTAssertTrue(deblockLabel.exists)
        deblockLabel.tap()

        XCTAssertFalse(blockedText.exists)
        XCTAssertTrue(startChatWithFriendButton.exists)

        // Third part: Opening chat with person
        startChatWithFriendButton.tap()

        let chatTitle = app.staticTexts.matching(NSPredicate(format: "label == %@", "App")).firstMatch
        XCTAssertTrue(chatTitle.exists)

    }
}
