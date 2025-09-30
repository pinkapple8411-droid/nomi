import Foundation
import FirebaseDatabase

class ChannelController: ObservableObject {
    @Published var errorMessage = ""
    @Published var userChannels: UserChannel = UserChannel()
    @Published var lastMessageActivityTimestamp: Date = Date()

    public func getUserChannel(forUserId: String) -> ChatChannel? {
        guard let currentUserId = FirebaseManager.shared.auth.currentUser?.uid else {
            return nil
        }
        return userChannels.channels.values.first(where: { $0.users.count <= 2 && $0.users.contains(currentUserId) && $0.users.contains(forUserId) })
    }

    func fetchUserChannels() {
        guard let uid = FirebaseManager.shared.auth.currentUser?.uid else {
            self.errorMessage = "Could not find firebase uid"
            print("No Firebase-user-ID found")
            return
        }

        FirebaseManager.shared.database.child("user-channel").child(uid).observe(.value, with: { [weak self] snapshot in
                guard let self = self else { return }

            guard let channelData = snapshot.value as? NSDictionary else {
                print("No channel data found in snapshot.")
                return
            }

            for (key, value) in channelData {
                if let keyStr = key as? String, let valueStr = value as? String {
                    self.userChannels.userChannels[keyStr] = valueStr
                    let channelType: ChannelTypes = {
                        switch valueStr {
                        case "privateChat": return .directMessage
                        case "accepted": return .group
                        case "general": return .general
                        default: return .group
                        }
                    }()
                    Task {
                        await self.fetchChannels(channel: channelType, id: keyStr, invited: valueStr != "privateChat" && valueStr != "accepted" && valueStr != "general")
                    }
                } else {
                    print("Invalid channel data found.")
                }
            }
        })
    }

    private func fetchChannels(channel: ChannelTypes, id: String, invited: Bool = false) async {
        let channelRef: DatabaseReference

        switch channel {
        case .general:
            guard let currentUser = await FirebaseController.fetchCurrentUser() else {
                print("No current user found")
                channelRef = FirebaseManager.shared.database.child("general-channel")
                return
            }
            channelRef = FirebaseManager.shared.database.child(currentUser.isParent ? "general-channel-parent" : "general-channel")
        case .directMessage:
            channelRef = FirebaseManager.shared.database.child("channels").child(id)
        case .group:
            channelRef = FirebaseManager.shared.database.child("group-channels").child(id)
        }

        channelRef.observe(.value, with: { [weak self] snapshot in
            guard let self = self else { return }
            guard let userChannel = ChatChannel(snapshot: snapshot) else {return}

            let channelKeyForStorage = (channel == .general) ? id : snapshot.key
            guard !channelKeyForStorage.isEmpty else {
                 print("Error: Invalid empty channel key determined.")
                 return
            }

            userChannel.isGroup = false
            if channel == .group || channel == .general {
                if channel == .group {
                    userChannel.setGroup(snapshot: snapshot)
                }
                userChannel.isGroup = true
            }

            userChannel.invited = invited
            self.userChannels.channels[channelKeyForStorage] = userChannel
            self.fetchMessage(channelId: channelKeyForStorage)
        })
    }

    private func fetchMessage(channelId: String) {
        FirebaseManager.shared.database.child("messages").child(channelId)
            .queryOrdered(byChild: "timestamp")
            .queryLimited(toLast: 20)
            .observe(.childAdded, with: { [weak self] snapshot in
                guard let self = self else { return }

                if let message = Message(snapshot: snapshot) {
                    self.userChannels.channels[channelId]?.messages[message.id] = message
                    self.userChannels.channels[channelId]?.messages.sort { $0.key < $1.key }

                    DispatchQueue.main.async {
                        self.lastMessageActivityTimestamp = Date()
                    }

                } else {
                    print("Fout bij het aanmaken van bericht bij snapshot: \(snapshot)")
                }
            })
    }

    func fetchChannelRequests(channelId: String, completion: @escaping ([String]?) -> Void) {
        FirebaseManager.shared.database.child("channel-requests").child(channelId)
            .observeSingleEvent(of: .value, with: { snapshot in
                var userIds: [String] = []

                for child in snapshot.children {
                    if let childSnapshot = child as? DataSnapshot {
                        let type = childSnapshot.value as? String ?? ""
                        if type == "requested" {
                            let userId = childSnapshot.key
                            userIds.append(userId)
                        }

                    }
                }
                completion(userIds)
            })
    }

    func acceptChannelRequest(channelId: String, userId: String, completion: @escaping (Bool, String?) -> Void) {
        let database = FirebaseManager.shared.database
        let channelRef = database.child("group-channels").child(channelId)
        channelRef.observeSingleEvent(of: .value) { snapshot in
            guard snapshot.exists() else {
                completion(false, "Channel does not exist.")
                return
            }
            let requestRef = database.child("channel-requests").child(channelId).child(userId)
            requestRef.observeSingleEvent(of: .value) { requestSnapshot in
                guard requestSnapshot.exists() else {
                    completion(false, "User request does not exist.")
                    return
                }

                requestRef.removeValue { error, _ in
                    if let error = error {
                        completion(false, "Failed to remove request: \(error.localizedDescription)")
                        return
                    }
                    channelRef.child("users").queryOrderedByKey()
                        .queryLimited(toLast: 1)
                        .observeSingleEvent(of: .value) { snapshot in
                            if let lastChild = snapshot.children.allObjects.first as? DataSnapshot {
                                let lastKey = Int(lastChild.key)! + 1
                                let usersRef = channelRef.child("users").child("\(lastKey)")
                                usersRef.setValue(userId) { error, _ in
                                    if let error = error {
                                        completion(false, "Failed to add user: \(error.localizedDescription)")
                                    } else {
                                        completion(true, nil)
                                    }
                                }
                            } else {
                                let usersRef = channelRef.child("users").child("0")
                                usersRef.setValue(userId) { error, _ in
                                    if let error = error {
                                        completion(false, "Failed to add user: \(error.localizedDescription)")
                                    } else {
                                        completion(true, nil)
                                    }
                                }
                                print("No users found in the channel.")
                            }
                        }
                    let database = FirebaseManager.shared.database
                    let userChannelRef = database.child("user-channel").child(userId)
                    userChannelRef.observeSingleEvent(of: .value) { snapshot in
                        guard snapshot.exists() else {
                            completion(false, "User-Channel does not exist.")
                            return
                        }
                        let listRef = userChannelRef.child(channelId)
                        listRef.observeSingleEvent(of: .value) { snapshot in
                            guard !snapshot.exists() else {
                                completion(false, "Does not have Channel.")
                                return
                            }
                            listRef.setValue("accepted") { error, _ in
                                if let error = error {
                                    completion(false, "Failed to add user-channel: \(error.localizedDescription)")
                                } else {
                                    completion(true, nil)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    func denyChannelRequest(channelId: String, userId: String, completion: @escaping (Bool, String?) -> Void) {
        let database = FirebaseManager.shared.database

        let channelRef = database.child("group-channels").child(channelId)
        channelRef.observeSingleEvent(of: .value) { snapshot in
            guard snapshot.exists() else {
                completion(false, "Channel does not exist.")
                return
            }

            let requestRef = database.child("channel-requests").child(channelId).child(userId)
            requestRef.observeSingleEvent(of: .value) { requestSnapshot in
                guard requestSnapshot.exists() else {
                    completion(false, "User request does not exist.")
                    return
                }

                requestRef.removeValue { error, _ in
                    if let error = error {
                        completion(false, "Failed to remove request: \(error.localizedDescription)")
                        return
                    }

                    completion(true, nil)
                }
            }
        }
    }
}
