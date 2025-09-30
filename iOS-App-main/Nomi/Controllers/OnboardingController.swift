import Foundation
import FirebaseAuth

class OnboardingController: ObservableObject {

    // MARK: Properties
    @Published var error: String = ""
    @Published var disabled: Bool = false

    @Published var oldPassword: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""

    @Published var selectedAvatar: String = ""
    @Published var selectedHobbies: [String] = []
    @Published var selectedChildren: [String] = []

    @Published var firstName: String = ""
    @Published var lastName: String = ""
    @Published var age: Int = 8
    @Published var city: String = ""
    @Published var bio: String = ""
    @Published var errorMessage = ""
    @Published var children: [String] = []

    var appState: AppState?
    var firebaseController: FirebaseController?

    func configure() {
        guard
            let appState = appState,
            let userProfile = appState.userProfile
        else {
            print(NomiError.guardError("OnboardingController -> configure()"))
            return errorMessage = NomiError.loadScreenError.localizedDescription
        }

        let encryptionAPI = EncryptionAPI()
        let postMessage = encryptionAPI.postString(from: ["firstName": userProfile.firstName, "lastName": userProfile.lastName, "city": userProfile.city, "bio": userProfile.bio, "children": userProfile.children])

        encryptionAPI.apiCall(apiRoute: "/decrypt", httpMethod: "POST", postString: postMessage) { result in
            switch result {
            case .success(let response):
                guard let responseDict = response["data"] as? [String: Any],
                    let firstName = responseDict["firstName"] as? String,
                    let lastName = responseDict["lastName"] as? String,
                    let bio = responseDict["bio"] as? String,
                    let city = responseDict["city"] as? String else {
                        return
                }

                let children = responseDict["children"] as? [String: Any] ?? [:]
                let childrenStrings = children.compactMap { $0.value as? String}

                self.firstName = firstName
                self.lastName = lastName
                self.city = city
                self.bio = bio
                self.age = userProfile.age
                self.children = childrenStrings

            case .failure(let error):
                print("Error decrypting message: \(error)")
            }
        }
    }

}

// MARK: Change password
extension OnboardingController {

    // A regex check for:
    // (?=.*[0-9])        # a digit must occur at least once
    // (?=.*[a-z])        # a lower case letter must occur at least once
    // (?=.*[A-Z])        # an upper case letter must occur at least once
    // (?=.*[!@#$%^&+=])   # a special character must occur at least once you can replace with your special characters
    // (?=\\S+$)          # no whitespace allowed in the entire string
    // .{4,}              # anything, at least six places though
    func isValidPassword(_ password: String) -> Bool {
        let passwordPattern = "^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])(?=.*[!@#$%^&+=])(?=\\S+$).{4,}$"
        return NSPredicate(format: "SELF MATCHES %@", passwordPattern).evaluate(with: password)
    }

    func changePassword() {
        if oldPassword.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
            error = NSLocalizedString("onboarding_controller_old_password", comment: "")
            return
        } else if password.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
            error = NSLocalizedString("onboarding_controller_new_password", comment: "")
            return
        } else if !isValidPassword(password) {
            error = NSLocalizedString("onbaording_controller_password_requirements", comment: "")
            return
        } else if confirmPassword.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
            error = NSLocalizedString("onboarding_controller_confirm_password", comment: "")
            return
        } else if password != confirmPassword {
            error = NSLocalizedString("onboarding_controller_password_do_not_match_message", comment: "")
            return
        }

        disabled = true

        Auth.auth().signIn(withEmail: appState!.user!.email!, password: oldPassword) { [weak self] _, error in
            guard let strongSelf = self else { return }

            if error != nil {
                print(error!.localizedDescription)
                strongSelf.error = NSLocalizedString("onboarding_controller_wrong_old_password", comment: "")
                strongSelf.disabled = false
                return
            } else {
                strongSelf.error = ""
            }

            Auth.auth().currentUser!.updatePassword(to: strongSelf.password, completion: { [weak self] error in
                guard let strongSelf = self else { return }

                if error != nil {
                    print(error!.localizedDescription)

                    strongSelf.error = error!.localizedDescription
                    strongSelf.disabled = false
                    return
                } else {
                    strongSelf.error = ""
                }

                strongSelf.appState!.userProfile!.next()
                strongSelf.firebaseController!.updateUserProfile()
                strongSelf.disabled = false
            })
        }
    }
}

// MARK: Hobbies
extension OnboardingController {

    func selectHobby(hobby: String) {
        guard let index = selectedHobbies.firstIndex(of: hobby) else {
            selectedHobbies.append(hobby)
            return
        }
        selectedHobbies.remove(at: index)
    }

    func isSelected(hobby: String) -> Bool {
        return selectedHobbies.contains(hobby)
    }

    func saveHobbies() {
        if selectedHobbies.count == 0 {
            selectedHobbies.append("")
        }

        let encryptionAPI = EncryptionAPI()
        let newHobbies = encryptionAPI.postString(from: ["hobbies": selectedHobbies])

        encryptionAPI.apiCall(apiRoute: "/encrypt", httpMethod: "POST", postString: newHobbies) { result in
            switch result {
            case .success(let response):
                guard let responseDict = response["data"] as? [String: Any] else {
                    return
                }

                let hobbies = responseDict["hobbies"] as? [String: Any] ?? [:]
                let hobbyStrings = hobbies.compactMap { $0.value as? String }

                self.appState!.userProfile!.hobbies = hobbyStrings
                self.firebaseController!.updateUserProfile()
            case .failure(let error):
                return
            }
        }

    }
}

// MARK: Children
extension OnboardingController {

    func selectChild(child: String) {
        guard let index = selectedChildren.firstIndex(of: child) else {
            selectedChildren.append(child)
            return
        }

        selectedChildren.remove(at: index)
    }

    func isSelected(child: String) -> Bool {
        return selectedChildren.contains(child)
    }

    func saveChildren() {
        if selectedChildren.count == 0 {
            selectedChildren.append("")
        }

        let encryptionAPI = EncryptionAPI()
        let newChildren = encryptionAPI.postString(from: ["children": selectedChildren])

        encryptionAPI.apiCall(apiRoute: "/encrypt", httpMethod: "POST", postString: newChildren) { result in
            switch result {
            case .success(let response):
                guard let responseDict = response["data"] as? [String: Any] else {
                    return
                }

                let children = responseDict["children"] as? [String: Any] ?? [:]
                let childrenStrings = children.compactMap { $0.value as? String }

                self.appState!.userProfile!.children = childrenStrings
                self.firebaseController!.updateUserProfile()
            case .failure(let error):
                return
            }
        }

    }
}

// MARK: PersonalInfo
extension OnboardingController {

    func savePersonalInfo() {
        let encryptionAPI = EncryptionAPI()
        let newPersonalInfo = encryptionAPI.postString(from: ["city": city, "bio": bio])

        encryptionAPI.apiCall(apiRoute: "/encrypt", httpMethod: "POST", postString: newPersonalInfo) { result in
            switch result {
            case .success(let response):
                guard let responseDict = response["data"] as? [String: Any],
                    let newBio = responseDict["bio"] as? String,
                    let newCity = responseDict["city"] as? String else {
                        return
                }

                let hobbies = responseDict["hobbies"] as? [String: Any] ?? [:]
                let hobbyStrings = hobbies.compactMap { $0.value as? String }

                self.appState!.userProfile!.city = newCity
                self.appState!.userProfile!.bio = newBio
                self.firebaseController!.updateUserProfile()
                Task {
                    await self.firebaseController!.addUserToGeneral()
                }
            case .failure(let error):
                return
            }
        }
    }
}
