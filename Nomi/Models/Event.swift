import Foundation
import FirebaseDatabase

struct Event: Identifiable, FirebaseModel {
    func toAnyObject() -> Any {
        return [
            "id": id,
            "createdAt": createdAt,
            "createdBy": createdBy,
            "description": description,
            "endTime": startTime,
            "location": location,
            "name": name,
            "participants": participants,
            "photo_urls": photo_urls,
            "startTime": startTime,
            "updatedAt": updatedAt,
            "updatedBy": updatedBy,
            "type": type,
            "meetLink": meetLink,
            "targetAudience": targetAudience
        ]
    }

    var createdAt: String? = ""
    var createdBy: String? = ""
    var description: String = ""
    var endTime: String = ""
    var location: String? = ""
    var name: String = ""
    var participants: [String: String]?
    var photo_urls: [String]? = [""]
    var startTime: String = ""
    var updatedAt: String? = ""
    var updatedBy: String? = ""
    var type: String? = ""
    var meetLink: String? = ""
    var targetAudience: String? = ""
    private(set) var id: String

    init(id: String,
         createdAt: String,
         createdBy: String,
         description: String,
         endTime: String,
         location: String,
         name: String,
         participants: [String: String],
         photo_urls: [String],
         startTime: String,
         updatedAt: String,
         updatedBy: String,
         type: String,
         meetLink: String,
         targetAudience: String? = "child"
    ) {
        self.createdAt = createdAt
        self.createdBy = createdBy
        self.description = description
        self.endTime = endTime
        self.location = location
        self.name = name
        self.participants = participants
        self.photo_urls = photo_urls
        self.startTime = startTime
        self.updatedAt = updatedAt
        self.updatedBy = updatedBy
        self.type = type
        self.id = id
        self.meetLink = meetLink
        self.targetAudience = targetAudience
    }
    init?(snapshot: DataSnapshot) {

        guard
            let value = snapshot.value as? [String?: AnyObject],
            let id = snapshot.key as? String,
            let createdAt = value["createdAt"] as? String?,
            let createdBy = value["createdBy"] as? String?,
            let description = value["description"] as? String,
            let endTime = value["endTime"] as? String,
            let startTime = value["startTime"] as? String,
            let location = value["location"] as? String?,
            let participanten = value["participants"] as? [String: String]?,
            let photoUrls = value["photo_urls"] as? [String]?,
            let name = value["name"] as? String,
            let updatedAt = value["updatedAt"] as? String?,
            let updatedBy = value["updatedBy"] as? String?,
            let type = value["type"] as? String?,
            let meetLink = value["meetLink"] as? String?
        else {
            print(NomiError.guardError("n -> init?(snapshot: \(snapshot)"))
            return nil
        }

        let targetAudience = (value["targetAudience"] as? String) ?? "child"

        self.id = id
        self.createdAt = createdAt
        self.name = name
        self.description = description
        self.createdBy = createdBy
        self.updatedBy = updatedBy
        self.updatedAt = updatedAt
        self.participants = participanten
        self.location = location
        self.startTime = startTime
        self.endTime = endTime
        self.photo_urls = photoUrls
        self.type = type
        self.meetLink = meetLink
        self.targetAudience = targetAudience

    }

}
extension Event {

    mutating func update(_ event: Event) {
        self.id = event.id
        self.createdAt = event.createdAt
        self.name = event.name
        self.description = event.description
        self.createdBy = event.createdBy
        self.updatedBy = event.updatedBy
        self.updatedAt = event.updatedAt
        self.participants = event.participants
        self.location = event.location
        self.startTime = event.startTime
        self.endTime = event.endTime
        self.photo_urls = event.photo_urls
        self.type = event.type
        self.meetLink = event.meetLink
        self.targetAudience = event.targetAudience
    }
}
