import XCTest

final class JoinEventUITest: BaseUITest {

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()

        login()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // Possible error: No event has been created so this test fails. Or you already joined the event.
    func testJoinEventTest() throws {
        let eventsPredicate = NSPredicate(format: "label == %@", "Events")
        let eventsTabButton = app.buttons.matching(eventsPredicate).firstMatch
        XCTAssertTrue(eventsTabButton.waitForExistence(timeout: 10))
        eventsTabButton.tap()

        let eventsPage = app.staticTexts["Events"]
        XCTAssertTrue(eventsPage.waitForExistence(timeout: 10), "Events screen should be visible")

        // Check if there are any events
        let events = app.buttons["event"]
        XCTAssertTrue(events.waitForExistence(timeout: 15), "Events channel should exist")

        // Open the first event
        events.firstMatch.tap()

        // Now look for the title in the event detail view
        let eventTitle = app.staticTexts.element(boundBy: 0)
        XCTAssertTrue(eventTitle.waitForExistence(timeout: 15), "Event title should be visible")

        let joinButton = app.buttons["join"].firstMatch
        XCTAssertTrue(joinButton.waitForExistence(timeout: 10), "Join button should be visible")

        // Join event
        var joinButtonText = joinButton.label
        joinButton.tap()
        XCTAssertTrue(joinButton.waitForExistence(timeout: 10), "Join button should still exist after tapping")
        XCTAssertTrue(joinButton.label != joinButtonText, "Join button text should've changed")

        // Leave event
        joinButtonText = joinButton.label
        joinButton.tap()
        XCTAssertTrue(joinButton.waitForExistence(timeout: 10), "Join button should still exist after tapping again")
        XCTAssertTrue(joinButton.label != joinButtonText, "Join button text should've changed")
    }
}
