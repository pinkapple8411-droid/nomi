import SwiftUI
import OrderedCollections
import FirebaseDatabase

class ChatChannel: Identifiable, ObservableObject, Equatable {
    static func == (lhs: ChatChannel, rhs: ChatChannel) -> Bool {
        return lhs.id == rhs.id
    }

    private(set) var id: String
    var createdAt: Int = Int(Date().timeIntervalSince1970)
    var users: [String] = []

    var displayName: String = ""
    var description: String = ""
    var avatar: String = ""
    var groupAdmin: String = ""

    var messages: OrderedDictionary<String, Message> = [:]

    var isGroup: Bool = false
    var isGeneral: Bool = false
    var invited: Bool = false

    init(id: String = UUID.init().uuidString,
         createdAt: Int = Int(Date().timeIntervalSince1970),
         users: [String] = []) {
        self.id = id
        self.createdAt = createdAt
        self.users = users
    }

    init?(snapshot: DataSnapshot) {
        guard
            let value = snapshot.value as? [String: AnyObject],
            let createdAt = value["createdAt"] as? Int
        else { return nil }

        let users = (value["users"] as? [String]) ?? []

        self.id = snapshot.key
        self.createdAt = createdAt
        self.users = users
    }

    func setGroup(snapshot: DataSnapshot) {
        self.isGroup = true

        guard
            let value = snapshot.value as? [String: AnyObject],
            let avatar = value["avatar"] as? String,
            let displayName = value["displayName"] as? String,
            let groupAdmin = value["groupAdmin"] as? String,
            let description = value["description"] as? String,
            let id = value["id"] as? String
        else {
            print(NomiError.guardError("Channel -> setGroup(snapshot: \(snapshot)"))
            return
        }

        if id == "general-channel" || id == "general-channel-parent" {
            isGeneral = true
        }

        self.avatar = avatar
        self.displayName = displayName
        self.groupAdmin = groupAdmin
        self.description = description
    }

    func toAnyObject() -> Any {
        return [
            "id": id,
            "createdAt": createdAt,
            "users": users
        ]
    }
}
