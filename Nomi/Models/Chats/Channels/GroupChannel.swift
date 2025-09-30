import Foundation
import FirebaseDatabase
import OrderedCollections

class GroupChannel: Identifiable, FirebaseModel, ObservableObject, Equatable {
    static func == (lhs: GroupChannel, rhs: GroupChannel) -> Bool {
        return lhs.id == rhs.id
    }

    private(set) var id: String
    var createdAt: Int = Int(Date().timeIntervalSince1970)
    var displayName: String
    var description: String
    var avatar: String
    var groupAdmin: String
    var users: [String] = []

    @Published var encryptedMessages: [Message] = []
    @Published var messages: [Message] = []
    private var newestMessages: [String: Message] = [:]
    var decryptedCounter = 0
    var requests: [String] = []

    init(id: String = UUID.init().uuidString,
         createdAt: Int = Int(Date().timeIntervalSince1970),
         displayName: String,
         description: String,
         avatar: String,
         groupAdmin: String,
         users: [String] = [],
         encryptedMessages: [Message] = [],
         requests: [String] = []) {
        self.id = id
        self.createdAt = createdAt
        self.displayName = displayName
        self.description = description
        self.avatar = avatar
        self.groupAdmin = groupAdmin
        self.users = users
        self.encryptedMessages = encryptedMessages
        self.requests = requests
    }

    init(chatChannel: ChatChannel) {
        self.id = chatChannel.id
        self.createdAt = chatChannel.createdAt
        self.users = chatChannel.users
        self.encryptedMessages = Array(chatChannel.messages.values)
        self.displayName = chatChannel.displayName
        self.description = chatChannel.description
        self.avatar = chatChannel.avatar
        self.groupAdmin = chatChannel.groupAdmin
        self.requests = []
    }

    init?(snapshot: DataSnapshot) {
        guard
            let value = snapshot.value as? [String: AnyObject],
            let id = value["id"] as? String,
            let createdAt = value["createdAt"] as? Int,
            let displayName = value["displayName"] as? String,
            let description = value["description"] as? String,
            let avatar = value["avatar"] as? String,
            let groupAdmin = value["groupAdmin"] as? String
        else {return nil}

        let users = (value["users"] as? [String]) ?? []

        self.id = id
        self.createdAt = createdAt
        self.displayName = displayName
        self.description = description
        self.avatar = avatar
        self.groupAdmin = groupAdmin
        self.users = users
    }

    func toAnyObject() -> Any {
        return [
            "id": id,
            "createdAt": createdAt,
            "displayName": displayName,
            "description": description,
            "avatar": avatar,
            "groupAdmin": groupAdmin,
            "users": users
        ]
    }
}

extension GroupChannel {
    func add(message: Message) {
        if newestMessages[message.id] != nil {
            return
        }
        if isMessageNew(message: message) {
            Task {
                do {
                    let decryptedMessage = try await message.getDecryptedMessage()
                    var newDay = false
                    if self.messages.isEmpty {
                        newDay = true
                    } else {
                        newDay = TimeService().hasNewDayStarted(startTime: message.timestamp, endTime: self.messages[0].timestamp)
                    }

                    var newMessage = Message(
                        id: message.id,
                        senderId: message.senderId,
                        message: decryptedMessage,
                        timestamp: message.timestamp,
                        imageURL: message.imageURL
                    )
                    newMessage.showDate = newDay

                    DispatchQueue.main.async {
                        self.messages.insert(newMessage, at: 0)
                    }
                } catch {
                    print("Fout bij decryptie: \(error)")
                }
            }
        } else {
            encryptedMessages.insert(message, at: 0)
        }
        self.objectWillChange.send()
    }

    func add(request: String) {
        requests.append(request)
    }

    func remove(request: String) {
        if let index = requests.firstIndex(of: request) {
            requests.remove(at: index)
        }
    }

    func add(user: String) {
        users.append(user)
    }

    func remove(user: String) {
        if let index = users.firstIndex(of: user) {
            users.remove(at: index)
        }
    }

    func addMessageDirectLoad(messages: [Message]) {
        for message in messages {
            newestMessages[message.id] = message
        }

        Task {
            do {
                var decryptedMessages: [Message] = []

                for message in messages {
                    var isNewDay = false
                    if decryptedMessages.count != 0 {
                        isNewDay = TimeService().hasNewDayStarted(startTime: message.timestamp, endTime: decryptedMessages.last!.timestamp)
                    }

                    let decryptedMessage = try await message.getDecryptedMessage()

                    if decryptedMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && message.imageURL == nil {
                        continue
                    }
                    var newMessage = Message(id: message.id, senderId: message.senderId, message: decryptedMessage, timestamp: message.timestamp, imageURL: message.imageURL)
                    newMessage.showDate = isNewDay
                    decryptedMessages.append(newMessage)
                }
                decryptedMessages = decryptedMessages.sorted { messageOne, messageTwo in
                    messageOne.timestamp > messageTwo.timestamp
                }

                DispatchQueue.main.async {
                    self.messages.append(contentsOf: decryptedMessages)
                }
            } catch {
                print("Fout bij decryptie: \(error)")
            }
        }
    }
    func isMessageNew(message: Message) -> Bool {
        let currentTime = Date()
        let timestampDate = Date(timeIntervalSince1970: TimeInterval(message.timestamp))

        let calendar = Calendar.current

        let minutesDifference = calendar.dateComponents([.minute], from: timestampDate, to: currentTime).minute!

        return minutesDifference < 1
    }

    func update(_ groupChannel: GroupChannel) {
        self.createdAt = groupChannel.createdAt
        self.displayName = groupChannel.displayName
        self.description = groupChannel.description
        self.avatar = groupChannel.avatar
        self.groupAdmin = groupChannel.groupAdmin
        self.users = groupChannel.users
    }
}
