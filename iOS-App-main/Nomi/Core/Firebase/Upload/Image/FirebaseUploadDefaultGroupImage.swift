import Foundation
import Firebase

class FirebaseUploadDefaultGroupImage: ImagePickerDelegate {

    func pickedImage(imageData: Data?, id: String, imageName: String = "default_avatar") {
        let groupId = id
        uploadToRealtimeDatabase(groupId: groupId, imageUrl: imageName)
    }

    private func uploadToRealtimeDatabase(groupId: String, imageUrl: String) {
        let databaseRef = Database.database().reference()
        let updateChild = ["group-channels/\(groupId)/avatar": imageUrl]

        databaseRef.updateChildValues(updateChild) { (error, _) in
            if let error = error {
                print("Data could not be saved: \(error)")
            }
        }
    }
}
