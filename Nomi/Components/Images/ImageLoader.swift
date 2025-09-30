import Foundation
import FirebaseStorage

class ImageLoader: ObservableObject {
    @Published var imageUrl: URL?

    init() {
        fetchImageUrl()
    }

    func fetchImageUrl() {
        let storageRef = Storage.storage().reference(withPath: "theme/theme_pictures")
        storageRef.listAll { result, error in
            if let error = error {
                print("Error fetching files:", error.localizedDescription)
                return
            }
            if let firstItem = result?.items.first {
                firstItem.downloadURL { url, error in
                    if let url = url {
                        DispatchQueue.main.async {
                            self.imageUrl = url
                        }
                    } else {
                        print("Error fetching URL:", error?.localizedDescription ?? "Unknown error")
                    }
                }
            }
        }
    }
}
