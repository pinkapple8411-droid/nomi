import Foundation
import FirebaseDatabase

struct Block: Identifiable, FirebaseModel {
    func toAnyObject() -> Any {
        return [
            "id": id,
            "blocked": blocked,
            "blocked_by": blocked_by,
            "timestamp": Int(timestamp)
        ]
    }

    var blocked: String
    var blocked_by: String
    var timestamp: Int
    var showDate = true
    private(set) var id: String

    init(id: String, blocked: String, blocked_by: String, timestamp: TimeInterval) {
        self.id = id
        self.blocked = blocked
        self.blocked_by = blocked_by
        self.timestamp = Int(timestamp)
    }

    init(id: String) {
        self.id = id
        self.blocked = ""
        self.blocked_by = ""
        self.timestamp = Int(Date().timeIntervalSince1970)
    }

    init?(snapshot: DataSnapshot) {
        guard
            let value = snapshot.value as? [String: AnyObject],
            let id = value["id"] as? String,
            let blocked = value["blocked"] as? String,
            let blocked_by = value["blocked_by"] as? String,
            let timestamp = value["timestamp"] as? Int
        else {
            print(NomiError.guardError("Block -> init?(snapshot: \(snapshot))"))
            return nil
        }

        self.id = id
        self.blocked = blocked
        self.blocked_by = blocked_by
        self.timestamp = timestamp
    }
    mutating func update(_ block: Block) {
        self.id = block.id
        self.blocked = block.blocked
        self.blocked_by = block.blocked_by
        self.timestamp = block.timestamp
    }

}
