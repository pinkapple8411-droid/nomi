import Foundation
import FirebaseDatabase
import OrderedCollections

class Channel: Identifiable, FirebaseModel, ObservableObject, Equatable {
    static func == (lhs: Channel, rhs: Channel) -> Bool {
        return lhs.id == rhs.id
    }

    private(set) var id: String
    var createdAt: Int = Int(Date().timeIntervalSince1970)
    var users: [String] = []

    @Published var encryptedMessages: [Message] = []
    @Published var messages: [Message] = []
    private var newestMessages: [String: Message] = [:]
    var decryptedCounter = 0

    init(id: String = UUID.init().uuidString,
         createdAt: Int = Int(Date().timeIntervalSince1970),
         users: [String] = [],
         encryptedMessages: [Message] = []
    ) {
        self.id = id
        self.createdAt = createdAt
        self.users = users
        self.encryptedMessages = encryptedMessages
    }

    init(chatChannel: ChatChannel) {
        self.id = chatChannel.id
        self.createdAt = chatChannel.createdAt
        self.users = chatChannel.users
        self.encryptedMessages = Array(chatChannel.messages.values)
    }

    init?(snapshot: DataSnapshot) {
        guard
            let value = snapshot.value as? [String: AnyObject],
            let id = value["id"] as? String,
            let createdAt = value["createdAt"] as? Int
        else {
            return nil
        }

        let users = (value["users"] as? [String]) ?? []

        self.id = id
        self.createdAt = createdAt
        self.users = users
    }

    func toAnyObject() -> Any {
        return [
            "id": id,
            "createdAt": createdAt,
            "users": users
        ]
    }
}

extension Channel {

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
}
