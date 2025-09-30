import Foundation
import Firebase

class FirebaseManager: NSObject {

    let auth: Auth
    let storage: Storage
    let database: DatabaseReference

    static let shared = FirebaseManager()

    override init() {
        FirebaseApp.configure()

        print("Before Firebase initialization")
        self.auth = Auth.auth()
        self.storage = Storage.storage()
        self.database = Database.database().reference()

        super.init()

//        self.auth.addStateDidChangeListener { (_, user) in
//            if let currentUser = user {
//                print("User logged in, userId: \(currentUser.uid)")
//            } else {
//                print("No user logged in.")
//            }
//        }
    }
}
