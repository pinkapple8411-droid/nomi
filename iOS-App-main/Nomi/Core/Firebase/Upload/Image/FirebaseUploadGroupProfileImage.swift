import Foundation
import Firebase
import FirebaseStorage

class FirebaseUploadGroupProfileImage: ImagePickerDelegate {

    func pickedImage(imageData: Data?, id: String, imageName: String = "default_avatar") {
        uploadToFirebaseStorage(id: id, imageData: imageData) { (url) in
            self.uploadToRealtimeDatabase(id: id, imageUrl: url)
        }
    }

    private func uploadToRealtimeDatabase(id: String, imageUrl: String) {
        let databaseRef = Database.database().reference()

        let updateChild = ["group-channels/\(id)/avatar": imageUrl]

        databaseRef.updateChildValues(updateChild) { (error, _) in
            if let error = error {
                print("Data could not be saved: \(error)")
            }
        }
    }

    private func uploadToFirebaseStorage(id: String, imageData: Data?, completion: @escaping ((String) -> Void)) {
        let uploadMetadata = StorageMetadata.init()
        uploadMetadata.contentType = "image/webp"

        let imageUploadRef = Storage.storage().reference(withPath: "groups/\(id)/images/profile_picture.webp")

        if let imageData {
            imageUploadRef.putData(imageData, metadata: uploadMetadata) { (_, error) in
                if let error = error {
                    print("Error while uploading image to Cloud Storage: \(error.localizedDescription)")
                    return
                }

                imageUploadRef.downloadURL(completion: { (url, _) in
                    if let urlText = url?.absoluteString {
                        completion(urlText)
                    }
                })
            }
        } else {
            return
        }
        return
    }
}
