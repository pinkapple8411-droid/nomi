import XCTest

final class LoginUITest: BaseUITest {

    override func setUpWithError() throws {
        continueAfterFailure = false

        app = XCUIApplication()
        app.launch()

        emailField = app.textFields["LoginEmailInput"]
        passwordField = app.secureTextFields["LoginPasswordInput"]
        loginButton = app.buttons["LoginButton"]
        homeViewTitle = app.staticTexts["HomeViewTitle"]
        loginError = app.staticTexts["LoginError"]
        profileButton = app.buttons["tab_profile"]

        logout()

    }

    override func tearDownWithError() throws {
        app = nil
        emailField = nil
        passwordField = nil
        loginButton = nil
        homeViewTitle = nil
    }

    func test01_EmptyEmail() throws {
        XCTAssertTrue(emailField.exists)
        emailField.tap()
        emailField.typeText("")

        XCTAssertTrue(passwordField.exists)
        passwordField.tap()
        passwordField.typeText("123!Wachtwoord")

        XCTAssertTrue(loginButton.exists)
        loginButton.tap()

        XCTAssertFalse(homeViewTitle.waitForExistence(timeout: 5))
        XCTAssertTrue(!loginError.label.isEmpty)
    }

    func test02_EmptyPassword() throws {
        XCTAssertTrue(emailField.exists)
        emailField.tap()
        emailField.typeText("test@test.com")

        XCTAssertTrue(passwordField.exists)
        passwordField.tap()
        passwordField.typeText("")

        XCTAssertTrue(loginButton.exists)
        loginButton.tap()

        XCTAssertFalse(homeViewTitle.waitForExistence(timeout: 5))
        XCTAssertTrue(!loginError.label.isEmpty)
    }

    func test03_WrongCombination() throws {
        XCTAssertTrue(emailField.exists)
        emailField.tap()
        emailField.typeText("test@test.com")

        XCTAssertTrue(passwordField.exists)
        passwordField.tap()
        passwordField.typeText("123!Wachtwoord")

        XCTAssertTrue(loginButton.exists)
        loginButton.tap()

        XCTAssertFalse(homeViewTitle.waitForExistence(timeout: 5))
        XCTAssertTrue(!loginError.label.isEmpty)
    }

    func test04_SuccessfulLogin() throws {
        XCTAssertTrue(emailField.exists)
        emailField.tap()
        /// Add a real email that is in the dev-database
        emailField.typeText("")

        XCTAssertTrue(passwordField.exists)
        passwordField.tap()
        /// Add a real password that is in the dev-database that is linked with the email above
        passwordField.typeText("")

        XCTAssertTrue(loginButton.exists)
        loginButton.tap()

        XCTAssertTrue(homeViewTitle.waitForExistence(timeout: 5))
    }

}
