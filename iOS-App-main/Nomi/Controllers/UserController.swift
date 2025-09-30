import Foundation
import OrderedCollections

import FirebaseDatabase

class UserController: ObservableObject {
    @Published var errorMessage = ""
    @Published var users: OrderedDictionary<String, UserProfile> = [:]
    @Published var allCompletedUsers: OrderedDictionary<String, UserProfile > = [:]
    @Published var currentUser: UserProfile?

    public func getCurrentUserAvatar() {
        guard let uid = FirebaseManager.shared.auth.currentUser?.uid
        else {
            self.errorMessage = "Could not find firebase uid"
            return
        }

        FirebaseManager.shared.database.child("users")
            .child(uid).observeSingleEvent(of: DataEventType.value, with: { snapshot in
                let userProfile = UserProfile(snapshot: snapshot)
                self.users[uid] = userProfile
            })
    }

    public func updateOnboardingPhase(onboardingPhase: UserProfile.OnboardingPhase) {
        guard let uid = FirebaseManager.shared.auth.currentUser?.uid
        else {
            self.errorMessage = "Could not find firebase uid"
            return
        }

        FirebaseManager.shared.database.child("users")
            .child(uid)
            .child("onboardingPhase")
            .setValue(onboardingPhase.rawValue)
    }

    func fetchCurrentUser() {
        guard let uid = FirebaseManager.shared.auth.currentUser?.uid else {
            self.errorMessage = "Could not find firebase uid"
            return
        }

        FirebaseManager.shared.database.child("users").child(uid)
            .observeSingleEvent(of: .value, with: { snapshot in
                guard snapshot.exists() else {
                    self.errorMessage = "User not found in database"
                    return
                }

                let userProfile = UserProfile(snapshot: snapshot) { userProfile in
                    if let user = userProfile {
                        DispatchQueue.main.async {
                            self.currentUser = user
                        }
                    } else {
                        self.errorMessage = "Failed to decode current user"
                    }
                }
            }) { error in
                self.errorMessage = "Failed to fetch current user: \(error.localizedDescription)"
            }
    }

    func fetchUsers() {
        guard let uid = FirebaseManager.shared.auth.currentUser?.uid else {
            DispatchQueue.main.async {
                self.errorMessage = "Could not find firebase uid"
            }
            return
        }

        DispatchQueue.main.async {
            self.errorMessage = "\(uid)"
        }

        FirebaseManager.shared.database.child("users")
            .queryOrdered(byChild: "onboardingPhase")
            .queryEqual(toValue: "completed")
            .observe(DataEventType.value, with: { snapshot in

                guard let items = snapshot.children.allObjects as? [DataSnapshot] else {
                    DispatchQueue.main.async {
                        self.errorMessage = "No data found"
                    }
                    return
                }

                for item in items {
                    guard let data = item.value as? NSDictionary else { return }
                    guard let id = data["id"] as? String else { return }

                    if id == uid {
                        continue
                    }

                    let userProfile = UserProfile(snapshot: item) { userProfile in
                        if let user = userProfile {
                            DispatchQueue.main.async {
                                self.users[id] = user
                            }
                        }
                    }
                }
            }) { error in
                DispatchQueue.main.async {
                    self.errorMessage = "Failed to fetch users"
                }
                print("Failed to fetch users", error)
            }
    }

}
