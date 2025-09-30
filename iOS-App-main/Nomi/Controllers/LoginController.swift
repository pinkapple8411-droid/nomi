import Foundation
import FirebaseAuth

class LoginController: ObservableObject {

    @Published var email: String = ""
    @Published var password: String = ""
    @Published var error: String = ""

    func login() {
        if email.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
            error = NSLocalizedString("login_controller_empty_email", comment: "")
            return
        } else if password.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
            error = NSLocalizedString("login_controller_empty_password", comment: "")
            return
        }
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] _, error in
            guard let strongSelf = self else { return }

            if error != nil {
                strongSelf.error = NSLocalizedString("login_controller_wrong_email_or_password", comment: "")
            } else {
                strongSelf.error = ""
                strongSelf.email = ""
                strongSelf.password = ""
            }
        }
    }

    func emptyCredentials() -> Bool {
        return email == "" && password == ""
    }
}
