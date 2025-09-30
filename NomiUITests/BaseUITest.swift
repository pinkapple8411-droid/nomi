import XCTest

class BaseUITest: XCTestCase {

    var app: XCUIApplication!
    var emailField: XCUIElement!
    var passwordField: XCUIElement!
    var loginButton: XCUIElement!
    var homeViewTitle: XCUIElement!
    var loginError: XCUIElement!
    var profileButton: XCUIElement!

    override func setUpWithError() throws {
        continueAfterFailure = false

        app = XCUIApplication()
        app.launch()
    }

    func logout() {
        let homeTabButton = app.buttons["tab_home"]
        if homeTabButton.exists {
            homeTabButton.tap()

            let profileButton = app.buttons["HomeViewTitle"]
            XCTAssertTrue(profileButton.exists)
            profileButton.tap()

            let toggleMenuProfileButton = app.buttons["ToggleMenuProfile"]
            toggleMenuProfileButton.tap()

            let logoutButton = app.buttons.matching(NSPredicate(format: "label == %@", "Uitloggen")).firstMatch
            logoutButton.tap()

            XCTAssertTrue(logoutButton.waitForExistence(timeout: 20))
            logoutButton.tap()
        }
    }

    func login() {
        emailField = app.textFields["LoginEmailInput"]
        if emailField.exists {
            passwordField = app.secureTextFields["LoginPasswordInput"]
            loginButton = app.buttons["LoginButton"]
            loginError = app.staticTexts["LoginError"]

            emailField.tap()
            /// Add a real email that is in the dev-database
            emailField.typeText("")

            passwordField.tap()
            /// Add a real password that is in the dev-database that is linked with the email above
            passwordField.typeText("")

            loginButton.tap()
        }
    }
}
