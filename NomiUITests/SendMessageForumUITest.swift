import XCTest

final class SendMessageForumUITest: BaseUITest {

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()

        login()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    func testSendForumChat() throws {
        // Find and tap on the "Chats" tab button
        let chatsTabButton = app.buttons["tab_chats"]
        XCTAssertTrue(chatsTabButton.waitForExistence(timeout: 10))
        chatsTabButton.tap()

        // Wait for the "Chats" screen to appear
        let chatPage = app.staticTexts["Chats"]
        XCTAssertTrue(chatPage.waitForExistence(timeout: 10), "Chats screen should be visible")

        // Tap on the "generalChannel" button to enter the group chat
        let generalChannel = app.buttons["generalChannel"]
        XCTAssertTrue(generalChannel.waitForExistence(timeout: 15), "General channel should exist")
        generalChannel.tap()

        // Verify the group chat view labeled "Forum" appears
        let groupChatViewElement = app.staticTexts["Forum"]
        XCTAssertTrue(groupChatViewElement.waitForExistence(timeout: 15), "GroupChatView should appear after tapping general channel")

        // Locate the chat input area (ChatInput view)
        let chatInput = app.textViews["chatInput"]
        XCTAssertTrue(chatInput.waitForExistence(timeout: 15), "chatInput should exist")

        chatInput.tap()
        chatInput.typeText("This is a unit test")

        // Tap the send button (paperplane.fill icon in ChatInput)

        print(app.debugDescription)

        let sendButton = app.buttons["sendChatButton"]
        XCTAssertTrue(sendButton.waitForExistence(timeout: 20))
        sendButton.tap()

        sleep(2)
        let messageText = app.staticTexts["This is a unit test"]
        XCTAssertTrue(messageText.waitForExistence(timeout: 10), "Sent message should appear in messages list")
    }
}
