import Foundation
import FirebaseDatabase

struct Message: Identifiable, FirebaseModel, Equatable {

    private(set) var id: String
    var senderId: String
    var message: String
    var timestamp: Int
    var showDate = false
    var imageURL: String?
    var replyToMessageId: String?

    init(id: String, senderId: String, message: String, timestamp: Int, imageURL: String? = nil, replyToMessageId: STring? = nil) {
        self.id = id
        self.senderId = senderId
        self.message = message
        self.timestamp = timestamp
        self.imageURL = imageURL
        self.replyToMessageId = replyToMessageId
    }

    init?(snapshot: DataSnapshot) {
        guard
            let value = snapshot.value as? [String: AnyObject],
            let id = value["id"] as? String,
            let senderId = value["senderId"] as? String,
            let message = value["message"] as? String,
            let timestamp = value["timestamp"] as? Int
        else {
            return nil
        }

        self.id = id
        self.senderId = senderId
        self.message = message
        self.imageURL = value["imageURL"] as? String
        self.timestamp = timestamp
        self.replyToMessageId = value["replyToMessageId"] as? String
    }

    func getDecryptedMessage() async throws -> String {
        let encryptionAPI = EncryptionAPI()
        let postMessage = encryptionAPI.postString(from: ["message": self.message])

        let response = try await encryptionAPI.apiCall(apiRoute: "/decrypt", httpMethod: "POST", postString: postMessage)
        guard let responseDict = response["data"] as? [String: String],
              let decryptedMessage = responseDict["message"] else {
            throw NomiError.guardError("Error decrypting message")
        }
        return decryptedMessage
    }

    func toAnyObject() -> Any {
        var dictionary: [String: Any] = [
            "id": id,
            "senderId": senderId,
            "message": message,
            "timestamp": timestamp
        ]
        if let imageURL = imageURL {
            dictionary["imageURL"] = imageURL
        }
        if let replyToMessageId = replyToMessageId {
            dictionary["replyToMessageId"] = replyToMessageId
        }
        return dictionary
    }
}
