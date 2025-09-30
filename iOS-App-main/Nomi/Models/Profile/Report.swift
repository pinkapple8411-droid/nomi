import Foundation
import FirebaseDatabase

struct Report: Identifiable, FirebaseModel {
    private(set) var id: String
    var report_string: String
    var reported: String
    var reported_by: String
    var timestamp: Int
    var showDate = true

    init(id: String, report_string: String, reported: String, reported_by: String, timestamp: TimeInterval) {
        self.id = id
        self.report_string = report_string
        self.reported = reported
        self.reported_by = reported_by
        self.timestamp = Int(timestamp)
    }

    init(id: String) {
        self.id = id
        self.report_string = ""
        self.reported = ""
        self.reported_by = ""
        self.timestamp = Int(Date().timeIntervalSince1970)
    }

    init?(snapshot: DataSnapshot) {
        guard
            let value = snapshot.value as? [String: AnyObject],
            let id = value["id"] as? String,
            let report_string = value["report_string"] as? String,
            let reported = value["reported"] as? String,
            let reported_by = value["reported_by"] as? String,
            let timestamp = value["timestamp"] as? Int
        else {
            print(NomiError.guardError("ChatMessage -> init?(snapshot: \(snapshot))"))
            return nil
        }

        self.id = id
        self.report_string = report_string
        self.reported = reported
        self.reported_by = reported_by
        self.timestamp = timestamp
    }

    func toAnyObject() -> Any {
        return [
            "id": id,
            "report_string": report_string,
            "reported": reported,
            "reported_by": reported_by,
            "timestamp": Int(timestamp)
        ]
    }
}
