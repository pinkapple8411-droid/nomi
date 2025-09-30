import XCTest

final class InfoUITest: BaseUITest {

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
        login()

    }

    override func tearDownWithError() throws {
        app = nil
    }

    func test01_InfoPageVisible() throws {
        let infoButton = app.buttons["tab_info"]
        XCTAssertTrue(infoButton.exists)
        infoButton.tap()

        XCTAssertTrue(app.staticTexts["InfoPageTitle"].exists)
        XCTAssertTrue(app.buttons["InfoItemMet kinderen"].exists)
        XCTAssertTrue(app.staticTexts["InfoItem3-5 jaar"].exists)
        XCTAssertTrue(app.staticTexts["InfoPageTitle"].label == "Bieb")
        XCTAssertTrue(app.buttons["InfoItemMet kinderen"].label == "Met kinderen")
        XCTAssertTrue(app.staticTexts["InfoItem3-5 jaar"].label == "3-5 jaar")

    }
    func test02_InfoCategoryPageVisible() throws {
        let infoButton = app.buttons["tab_info"]
        XCTAssertTrue(infoButton.exists)
        infoButton.tap()

        XCTAssertTrue(app.staticTexts["InfoPageTitle"].exists)

        let categoryButton = app.buttons["InfoItemMet kinderen"]
        XCTAssertTrue(categoryButton.exists)
        categoryButton.tap()

        XCTAssertTrue(app.staticTexts["Met kinderenCategoryTitle"].exists)
        XCTAssertTrue(app.buttons["InfoItemHet kind"].exists)
        XCTAssertTrue(app.staticTexts["Met kinderenCategoryTitle"].label == "Met kinderen")
        XCTAssertTrue(app.buttons["InfoItemHet kind"].label == "Het kind")

    }
    func test03_InfoLinkClicked() throws {
        let infoButton = app.buttons["tab_info"]
        XCTAssertTrue(infoButton.exists)
        infoButton.tap()

        XCTAssertTrue(app.staticTexts["InfoPageTitle"].exists)

        let categoryButton = app.buttons["InfoItemMet kinderen"]
        XCTAssertTrue(categoryButton.exists)
        categoryButton.tap()

        XCTAssertTrue(app.staticTexts["Met kinderenCategoryTitle"].exists)

        let childCategoryButton = app.buttons["InfoItemHet kind"]
        XCTAssertTrue(childCategoryButton.exists)
        childCategoryButton.tap()

        XCTAssertTrue(app.staticTexts["Het kindCategoryTitle"].exists)
        XCTAssertTrue(app.staticTexts["Het kindCategoryTitle"].label == "Het kind")

        let infoLink = app.staticTexts["InfoItemtweeInEen"]
        XCTAssertTrue(infoLink.exists)
        XCTAssertTrue(infoLink.label == "tweeInEen")

        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == 0"), object: app)
        let result = XCTWaiter().wait(for: [expectation], timeout: 5.0)
    }

}
