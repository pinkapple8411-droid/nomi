import SwiftUI
import UIKit
import Foundation

class ProfileController: UIViewController, ObservableObject {

    var appState: AppState?
    var firebaseController: FirebaseController?

    @Published var firstName = ""
    @Published var lastName = ""
    @Published var age = 0
    @Published var city = ""
    @Published var bio = ""
    @Published var avatar = ""
    @Published var color = "badAssPink"
    @Published var hobbies = ""
    @Published var isBlocked = false
    @Published var favorites = ""

    @Published var errorMessage = ""
    @Published var showColorPicker = false
    @Published var showAvatarPicker = false
    @Published var showSignOutAlert = false
    @Published var showReportForm = false

    func configure() {
        guard
            let appState = appState,
            let userProfile = appState.userProfile
        else {
            print(NomiError.guardError("ProfileController -> configure()"))
            return errorMessage = NomiError.loadScreenError.localizedDescription
        }

        firstName = userProfile.firstName
        lastName = userProfile.lastName
        age = userProfile.age
        city = userProfile.city
        bio = userProfile.bio
        avatar = userProfile.avatar
        hobbies = userProfile.hobbies.joined(separator: ", ")
        favorites = userProfile.favorites.joined(separator: ", ")
    }
}
