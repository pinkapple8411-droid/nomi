import XCTest

final class EditProfileUITest: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    func testEditProfile() throws {
        findAndTapButton(findButton: "HomeViewTitle")
        findAndTapButton(findButton: "editProfileButton")
// TODO: FIX LATER
//        // change bio
//        var inputField = app.textViews["profileBio"]
//        XCTAssertTrue(inputField.waitForExistence(timeout: 15))
//        inputField.tap()
//        inputField.press(forDuration: 1.5)
//
//        let selectAllMenuItem = app.menuItems["Select All"]
//        if selectAllMenuItem.waitForExistence(timeout: 2) {
//            selectAllMenuItem.tap()
//        } else {
//            inputField.tap(withNumberOfTaps: 3, numberOfTouches: 1)
//        }
//        let dateNow = String(Date().timeIntervalSince1970)
//        inputField.typeText(dateNow)
//        sleep(5)
//        // Go back to see changes
//        findAndTapButton(findButton: "profileBackButton")
//        let changedBio = app.staticTexts[dateNow]
//        XCTAssertTrue(changedBio.waitForExistence(timeout: 20))

        // Change hobbies
//        findAndTapButton(findButton: "editProfileButton")
        while true {
            let hobbyButtons = app.otherElements["profileHobbies"].buttons
            if hobbyButtons.count == 0 {
                break
            }
            let firstHobby = hobbyButtons.element(boundBy: 0)
            if firstHobby.exists {
                firstHobby.tap()
            }
        }

        // Add a new hobby via the input field.
        let inputField = app.textFields["profileHobbyInput"]
        XCTAssertTrue(inputField.waitForExistence(timeout: 25))
        inputField.tap()
        inputField.typeText("voetbal")
        findAndTapButton(findButton: "profileHobbyButton")
        XCTAssertTrue(app.staticTexts["voetbal"].waitForExistence(timeout: 25))

        // Add a new hobby via the hobby selector.
        findAndTapButton(findButton: "profileHobbyMoreButton")
        // first remove all hobbies
        let soccerHobby = app.otherElements["hobbyButtons"].buttons.firstMatch
        soccerHobby.tap()

        // save them
        findAndTapButton(findButton: "hobbySaveButton")
        findAndTapButton(findButton: "profileBackButton")
    }

    func findAndTapButton(findButton: String) {
        let button = app.buttons[findButton]
        XCTAssertTrue(button.waitForExistence(timeout: 10))
        button.tap()
    }
}
