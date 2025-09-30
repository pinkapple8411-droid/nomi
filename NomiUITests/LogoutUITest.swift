import XCTest

final class LogoutUITest: BaseUITest {

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()

        login()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // Possible error: You need to be logged in.
    func testLogout() {
        let homeTabButton = app.buttons["tab_home"]
        XCTAssertTrue(homeTabButton.waitForExistence(timeout: 10))
        homeTabButton.tap()
        let profileButton = app.buttons["HomeViewTitle"]
        XCTAssertTrue(profileButton.exists)
        profileButton.tap()

        let toggleMenuProfileButton = app.buttons["ToggleMenuProfile"]
        XCTAssertTrue(toggleMenuProfileButton.waitForExistence(timeout: 10))
        toggleMenuProfileButton.tap()

        let logoutButton = app.buttons.matching(NSPredicate(format: "label == %@", "Uitloggen")).firstMatch
        XCTAssertTrue(logoutButton.waitForExistence(timeout: 15))
        logoutButton.tap()

        XCTAssertTrue(logoutButton.waitForExistence(timeout: 20))
        logoutButton.tap()
    }

}
