import Foundation
import Firebase

class FirebaseUploadDefaultProfileImage: ImagePickerDelegate {

    func pickedImage(imageData: Data?, id: String, imageName: String = "default_avatar") {
        let userId = id
        uploadToRealtimeDatabase(userId: userId, imageUrl: imageName)
    }

    private func uploadToRealtimeDatabase(userId: String, imageUrl: String) {
        let databaseRef = Database.database().reference()

        let updateChild = ["users/\(userId)/avatar": imageUrl]

        databaseRef.updateChildValues(updateChild) { (error, _) in
            if let error = error {
                print("Data could not be saved: \(error)")
            }
        }
    }
}
