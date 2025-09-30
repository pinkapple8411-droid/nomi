import Foundation
import FirebaseDatabase

struct InfoCategory: Identifiable, FirebaseModel, Hashable {
    func toAnyObject() -> Any {
        return [
            "id": id,
            "title": title,
            "icon": icon,
            "link": link,
            "infoChildren": infoChildren,
            "isParent": isParent
        ]
    }

    private(set) var id: String
    var title: String? = ""
    var link: String? = ""
    var icon: String? = ""
    var infoChildren: [InfoCategory]? = []
    var isParent: Bool = false

    init(id: String,
         title: String? = "",
         link: String? = "",
         icon: String? = "",
         infoChildren: [InfoCategory]? = [],
         isParent: Bool = false
    ) {
        self.title = title
        self.id = id
        self.icon = icon
        self.link = link
        self.infoChildren = infoChildren
        self.isParent = isParent
    }

    init?(id: String, data: [String: AnyObject]) {
        self.id = id
        self.title = data["title"] as? String
        self.icon = data["icon"] as? String
        self.link = data["link"] as? String
        self.isParent = (data["isParent"] as? Bool) ?? false
        var tempInfoChildren: [InfoCategory] = []
        if let childrenDict = data["infoChildren"] as? [String: [String: AnyObject]] {
            for (childKey, childData) in childrenDict {
                if let childCategory = InfoCategory(id: childKey, data: childData) {
                    tempInfoChildren.append(childCategory)
                }
            }
        }
        self.infoChildren = tempInfoChildren
    }

    init?(snapshot: DataSnapshot) {
        guard
            let value = snapshot.value as? [String: AnyObject],
            let title = value["title"] as? String,
            let link = value["link"] as? String
        else {
            print(NomiError.guardError("infoCategory -> init?(snapshot: \(snapshot)"))
            return nil
        }

        let isParent = (value["isParent"] as? Bool) ?? false
        let icon = (value["icon"] as? String) ?? ""

        let id = snapshot.key

        self.id = id
        self.title = title
        self.icon = icon
        self.link = link
        self.isParent = isParent

        var tempInfoChildren: [InfoCategory] = []
        if let childrenDict = value["infoChildren"] as? [String: [String: AnyObject]] {
            for (key, childValue) in childrenDict {
                if let category = InfoCategory(id: key, data: childValue) {
                    if !(tempInfoChildren.contains(category)) {
                        tempInfoChildren.append(category)
                    }
                }
            }
        }
        self.infoChildren = tempInfoChildren
    }
}
