import Foundation
import FirebaseDatabase

class EditProfileController: ObservableObject {
    @Published var currentUser: UserProfile?

    private lazy var dbRef = FirebaseManager.shared.database.child("users")
    private let encryptionAPI = EncryptionAPI()

    func listenToRealtimeDatabase() {
        if let id = FirebaseManager.shared.auth.currentUser?.uid {
            dbRef.child(id).observeSingleEvent(of: DataEventType.value, with: { snapshot in

                UserProfile(snapshot: snapshot) { userProfile in
                    if var profile = userProfile {
                        // Since publishing changes from background threads is not allowed. Schedule the block to be executed on the main thread.
                        DispatchQueue.main.async {
                            self.currentUser = profile
                        }
                    }
                }
            })
        }
    }

    func updateCity(newCity: String) {
        let newCity = encryptionAPI.postString(from: ["city": newCity])

        encryptionAPI.apiCall(apiRoute: "/encrypt", httpMethod: "POST", postString: newCity) { result in
            switch result {
            case .success(let response):
                guard let responseDict = response["data"] as? [String: String] else {
                    return
                }

                if let id = FirebaseManager.shared.auth.currentUser?.uid {
                    self.dbRef.child(id).child("city").setValue(responseDict["city"]!)
                }
            case .failure(let error):
                return
            }
        }
    }

    func updateBio(newBio: String) {
        let chatMessage = encryptionAPI.postString(from: ["bio": newBio])

        encryptionAPI.apiCall(apiRoute: "/encrypt", httpMethod: "POST", postString: chatMessage) { result in
            switch result {
            case .success(let response):
                guard let responseDict = response["data"] as? [String: String] else {
                    return
                }

                if let id = FirebaseManager.shared.auth.currentUser?.uid {
                    self.dbRef.child(id).child("bio").setValue(responseDict["bio"]!)
                }
            case .failure(let error):
                return
            }
        }
    }

    func updateChildren(newChildren: [String]) {
        guard !newChildren.isEmpty else {
            if let id = FirebaseManager.shared.auth.currentUser?.uid {
                self.dbRef.child(id).child("children").setValue("")
            }
            return
        }

        let newChildrenString = encryptionAPI.postString(from: ["children": newChildren])

        encryptionAPI.apiCall(apiRoute: "/encrypt", httpMethod: "POST", postString: newChildrenString) { result in
            switch result {
            case .success(let response):
                guard let responseDict = response["data"] as? [String: Any] else {
                    return
                }

                if let id = FirebaseManager.shared.auth.currentUser?.uid {
                    self.dbRef.child(id).child("children").setValue(responseDict["children"]!)
                }
            case .failure:
                return
            }
        }
    }

    func updateHobbies(newHobbies: [String]) {
        guard !newHobbies.isEmpty else {
            if let id = FirebaseManager.shared.auth.currentUser?.uid {
                self.dbRef.child(id).child("hobbies").setValue("")
            }
            return
        }

        let newHobbiesString = encryptionAPI.postString(from: ["hobbies": newHobbies])

        encryptionAPI.apiCall(apiRoute: "/encrypt", httpMethod: "POST", postString: newHobbiesString) { result in
            switch result {
            case .success(let response):
                guard let responseDict = response["data"] as? [String: Any] else {
                    return
                }

                if let id = FirebaseManager.shared.auth.currentUser?.uid {
                    self.dbRef.child(id).child("hobbies").setValue(responseDict["hobbies"]!)
                }
            case .failure(let _):
                return
            }
        }
    }

    func updateFavorites(favorites: [String]) {
        if let id = FirebaseManager.shared.auth.currentUser?.uid {
            dbRef.child(id).child("favorites").setValue(favorites)
        }
    }

    func updateAvatar(newAvatar: String) {
        if let id = FirebaseManager.shared.auth.currentUser?.uid {
            dbRef.child(id).child("avatar").setValue(newAvatar)
        }
    }

    func updateColor(newColor: String) {
        if let id = FirebaseManager.shared.auth.currentUser?.uid {
            dbRef.child(id).child("color").setValue(newColor)
        }
    }

    func stopListening() {
        dbRef.removeAllObservers()
    }
}
