import Foundation
import FirebaseAuth

protocol ManageAuth {
    func reAuthenticateUser(with: AuthCredential, _ completion: @escaping () -> Void)
    func changePassword(password: String, verifyPassword: String, _ completion: @escaping () -> Void)
}

class AuthController: ManageAuth, ObservableObject {
    @Published var authState: AuthState?
    @Published var errorMessage: String?

    private let currentUser = FirebaseManager.shared.auth.currentUser

    func reAuthenticateUser(with credential: AuthCredential, _ completion: @escaping () -> Void) {
        authState = .loading
        errorMessage = nil

        currentUser?.reauthenticate(with: credential) { (_, error)  in
            if let error = error {
                print(error.localizedDescription)
                self.errorMessage = NSLocalizedString("edit_profile_change_password_wrong_current_password", comment: "")
                self.authState = .failed
            } else {
                self.errorMessage = nil
                self.authState = .succes
            }
            completion()
        }
    }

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

    func changePassword(password: String, verifyPassword: String, _ completion: @escaping () -> Void ) {
        errorMessage = nil

        if password.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
            errorMessage = NSLocalizedString("onboarding_controller_new_password", comment: "")
            return
        } else if !isValidPassword(password) {
            let text: String = NSLocalizedString("onboarding_controller_password_requirements", comment: "")
            errorMessage = text
            return
        } else if verifyPassword.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
            errorMessage = NSLocalizedString("onboarding_controller_confirm_password", comment: "")
            return
        } else if password != verifyPassword {
            errorMessage = NSLocalizedString("onboarding_controller_password_do_not_match_message", comment: "")
            return
        }

        authState = .loading

        currentUser?.updatePassword(to: verifyPassword, completion: { error in

            if let error = error {
                self.errorMessage = error.localizedDescription
                self.authState = .failed
            } else {
                self.errorMessage = nil
                self.authState = .succes
            }
            completion()
        })
    }
}
