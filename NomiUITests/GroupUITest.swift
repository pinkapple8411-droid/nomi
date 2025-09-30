import XCTest

final class GroupUITest: BaseUITest {

    override func setUpWithError() throws {
        continueAfterFailure = false

        app = XCUIApplication()
        app.launch()

        login()

    }

    override func tearDownWithError() throws {
        app = nil
    }

    // Possible error: No other users in the app, so it can't find any to add to the new group
    func testAddGroupAndLeave() throws {
        // First part: add new group
        let chatsButton = app.buttons["tab_chats"]
        XCTAssertTrue(chatsButton.waitForExistence(timeout: 5))
        chatsButton.tap()

        let makeNewChatButton = app.buttons["makeNewChatButton"]
        XCTAssertTrue(makeNewChatButton.exists)
        makeNewChatButton.tap()

        let makeNewGroupChatButton = app.buttons["makeNewGroupChatButton"]
        XCTAssertTrue(makeNewGroupChatButton.exists)
        makeNewGroupChatButton.tap()

        let addAppAdminButton = app.buttons["Choosing App"]
        XCTAssertTrue(addAppAdminButton.exists)
        addAppAdminButton.tap()

        let nextStepCreatingGroupButton = app.buttons["NextStepCreatingGroupchatButton"]
        XCTAssertTrue(nextStepCreatingGroupButton.exists)
        nextStepCreatingGroupButton.tap()

        let groupname = "UITestgroup"
        let groupNameInput = app.textFields["groupNameInput"]
        XCTAssertTrue(groupNameInput.exists)
        groupNameInput.tap()
        groupNameInput.typeText(groupname)

        let confirmAddNewGroupButton = app.buttons["ConfirmAddNewGroupButton"]
        XCTAssertTrue(confirmAddNewGroupButton.exists)
        confirmAddNewGroupButton.tap()

        // Second part: check if the group is made and after creating get send to the groupchat
        let chatTitle = app.staticTexts.matching(NSPredicate(format: "label == %@", groupname)).firstMatch
        XCTAssertTrue(chatTitle.waitForExistence(timeout: 5))

        // Third part: leave the group
        let showGroupInfoButton = app.buttons["showGroupInfoButton"]
        XCTAssertTrue(showGroupInfoButton.exists)
        showGroupInfoButton.tap()

        let leaveGroupchatButton = app.buttons["leaveGroupchatButton"]
        XCTAssertTrue(leaveGroupchatButton.exists)
        leaveGroupchatButton.tap()

        /// Verlaten is hardcoded, since NSLocalizedString can not be used in the tests
        let confirmationLeaveButton = app.buttons.matching(NSPredicate(format: "label == %@", "Verlaten")).firstMatch
        XCTAssertTrue(confirmationLeaveButton.exists)
        confirmationLeaveButton.tap()

        // Fourth part: confirm get send to chats page and group isnt there anymore
        let chatViewTitle = app.staticTexts.matching(NSPredicate(format: "label == %@", "Chats")).firstMatch
        XCTAssertTrue(chatViewTitle.exists)

    }
}
