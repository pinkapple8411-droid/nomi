import XCTest

final class FavoriteUITest: BaseUITest {

    var favoritesTitle: XCUIElement!
    var favoritePerson: XCUIElement!

    override func setUpWithError() throws {
        continueAfterFailure = false

        app = XCUIApplication()
        app.launch()
        favoritesTitle = app.staticTexts["FavoritesTitle"]

        login()

    }

    override func tearDownWithError() throws {
        app = nil
        favoritesTitle = nil
        favoritePerson = nil
    }

    // Possible error: No other users in the app, so it can't find any to add to favorites
    // This test will be with the assumption no favorites are added to the profile
    func testAddAndRemoveFavorite() throws {
        // First part of test: Adding favorite
        XCTAssertFalse(favoritesTitle.exists)

        let facebookButton = app.buttons["tab_facebook_feature"]
        XCTAssertTrue(facebookButton.exists)
        facebookButton.tap()

        let appAdmin = app.staticTexts.matching(NSPredicate(format: "label == %@", "APP BEHEERDER")).firstMatch
        XCTAssertTrue(appAdmin.exists)
        appAdmin.tap()

        let favoriteButton = app.buttons["MakeFavoriteButton"]
        XCTAssertTrue(favoriteButton.exists)
        favoriteButton.tap()

        let closeOtherFriendProfileButton = app.buttons["CloseOtherProfileButton"]
        XCTAssertTrue(closeOtherFriendProfileButton.exists)
        closeOtherFriendProfileButton.tap()

        let homeButton = app.buttons["tab_home"]
        XCTAssertTrue(homeButton.exists)
        homeButton.tap()

        favoritePerson = app.staticTexts["App Beheerder Home"]
        XCTAssertTrue(favoritesTitle.exists)
        XCTAssertTrue(favoritePerson.exists)

        // Second part of the test: Opening the chat with a person in the favorite list
        favoritePerson.tap()

        let chatTitle = app.staticTexts.matching(NSPredicate(format: "label == %@", "App")).firstMatch
        XCTAssertTrue(chatTitle.exists)

        // Third part of the test: Removing the favorite
        facebookButton.tap()
        appAdmin.tap()
        favoriteButton.tap()
        closeOtherFriendProfileButton.tap()
        homeButton.tap()

        XCTAssertFalse(favoritesTitle.exists)
        XCTAssertFalse(favoritePerson.exists)
    }
}
