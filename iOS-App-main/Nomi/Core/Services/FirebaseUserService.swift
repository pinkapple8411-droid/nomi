import Foundation

import Firebase
import FirebaseAuth

public class FirebaseUserService: UserService {
    public static let shared = FirebaseUserService()

    public func getUid() -> String {
        guard let userID = Auth.auth().currentUser?.uid else { return "" }

        return userID
    }

    public func getProfileImageResourceUrl(_ completion: @escaping (String) -> Void) {
        var profileImageResourceUrl = "default_avatar"
        let userId = getUid()
        let dbRef = Database.database().reference().child("users").child(userId).child("avatar").observeSingleEvent(of: .value) { [weak self] snapshot in

            completion(snapshot.value as? String ?? "default_avatar")
        }
    }
}
