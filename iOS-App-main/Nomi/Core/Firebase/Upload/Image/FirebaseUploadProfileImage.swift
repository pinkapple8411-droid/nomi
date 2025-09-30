import Foundation
import Firebase
import FirebaseStorage
import FirebaseDatabase

class FirebaseUploadProfileImage: ImagePickerWithCallback {

    func pickedImage(imageData: Data?, id: String, imageName: String, completion: @escaping (String) -> Void) {
        self.uploadImageAndGetURL(
            userId: id,
            fixedImageNameForStorage: "profile_picture",
            imageData: imageData,
            externalCompletion: completion
        )
    }

    func pickedImage(imageData: Data?, id: String, imageName: String) {
        self.uploadImageAndGetURL(
            userId: id,
            fixedImageNameForStorage: "profile_picture",
            imageData: imageData,
            externalCompletion: nil
        )
    }

    private func uploadImageAndGetURL(
        userId: String,
        fixedImageNameForStorage: String,
        imageData: Data?,
        externalCompletion: ((String) -> Void)?
    ) {
        guard let data = imageData else {
            print("FirebaseUploadProfileImage Error: No image data to upload for user \(userId).")
            externalCompletion?("")
            return
        }

        let uploadMetadata = StorageMetadata()
        uploadMetadata.contentType = "image/webp"

        let imagePath = "users/\(userId)/images/\(fixedImageNameForStorage).webp"
        let imageUploadRef = Storage.storage().reference(withPath: imagePath)

        imageUploadRef.putData(data, metadata: uploadMetadata) { (_, error) in
            if let error = error {
                print("Error uploading image to Cloud Storage (\(imagePath)): \(error.localizedDescription)")
                externalCompletion?("")
                return
            }

            imageUploadRef.downloadURL { (url, downloadError) in
                if let downloadError = downloadError {
                    print("Error getting download URL for \(imagePath): \(downloadError.localizedDescription)")
                    externalCompletion?("")
                    return
                }

                if let urlText = url?.absoluteString {
                    externalCompletion?(urlText)
                    self.updateUserAvatarInDatabase(userId: userId, imageUrl: urlText)
                } else {
                    print("FirebaseUploadProfileImage Error: Download URL is nil for \(imagePath).")
                    externalCompletion?("")
                }
            }
        }
    }

    private func updateUserAvatarInDatabase(userId: String, imageUrl: String) {
        let databaseRef = Database.database().reference()
        let userAvatarDbPath = "users/\(userId)/avatar"

        databaseRef.child(userAvatarDbPath).setValue(imageUrl) { (error, _) in
            if let error = error {
                print("Realtime Database: Could not save avatar URL at \(userAvatarDbPath): \(error.localizedDescription)")
            } else {
                print("Realtime Database: Avatar URL updated successfully at \(userAvatarDbPath).")
            }
        }
    }
}
