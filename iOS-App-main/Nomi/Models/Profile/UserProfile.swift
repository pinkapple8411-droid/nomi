import Foundation
import FirebaseDatabase

// MARK: Add JSONSerialization
// https://www.raywenderlich.com/29394678-firebase-real-time-database-tutorial-for-ios#toc-anchor-013
struct UserProfile: Identifiable, FirebaseModel, Equatable {

    private(set) var id: String
    var firstName: String
    var lastName: String
    var age: Int
    var birthdate: String
    var city: String
    var bio: String
    var avatar: String
    var hobbies: [String] = []
    var onboardingPhase: OnboardingPhase
    var favorites: [String] = []
    var canPrivateChat: Bool
    var isInvisibleUser: Bool
    var isParent: Bool
    var children: [String] = []

    init(id: String,
         firstName: String,
         lastName: String,
         age: Int,
         birthdate: String,
         city: String,
         bio: String,
         avatar: String,
         hobbies: [String],
         blocked: Bool,
         onboardingPhase: OnboardingPhase,
         favorites: [String],
         canPrivateChat: Bool,
         isInvisibleUser: Bool,
         isParent: Bool = false,
         children: [String] = []) {

        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.age = age
        self.birthdate = birthdate
        self.city = city
        self.bio = bio
        self.avatar = avatar
        self.hobbies = hobbies
        self.onboardingPhase = onboardingPhase
        self.favorites = favorites
        self.canPrivateChat = canPrivateChat
        self.isInvisibleUser = isInvisibleUser
        self.isParent = isParent
        self.children = children
    }

    init(id: String) {
        self.id = id
        self.firstName = ""
        self.lastName = ""
        self.age = 0
        self.city = ""
        self.bio = ""
        self.avatar = ""
        self.birthdate = ""
        self.onboardingPhase = OnboardingPhase.welcomeSetup
        self.canPrivateChat = true
        self.isInvisibleUser = false
        self.isParent = false
        self.children = []
    }

    init?(snapshot: DataSnapshot) {

        guard
            let value = snapshot.value as? [String: AnyObject],
            let id = value["id"] as? String,
            let firstName = value["firstName"] as? String,
            let lastName = value["lastName"] as? String,
            let age = value["age"] as? Int,
            let birthdate = value["birthdate"] as? String,
            let city = value["city"] as? String,
            let bio = value["bio"] as? String,
            let avatar = value["avatar"] as? String,
            let onboardingPhaseAsString = value["onboardingPhase"] as? String,
            let onboardingPhase = OnboardingPhase(rawValue: onboardingPhaseAsString)
        else {
            print("\(NomiError.guardError("UserProfile -> init?(snapshot: \(snapshot))"))")
            return nil
        }

        let hobbies = (value["hobbies"] as? [String]) ?? []
        let favorites = (value["favorites"] as? [String]) ?? []
        let children = (value["children"] as? [String]) ?? []
        let canPrivateChat = (value["canPrivateChat"] as? Bool) ?? false
        let isInvisibleUser = (value["isInvisibleUser"] as? Bool) ?? false
        let isParent = (value["isParent"] as? Bool) ?? false

        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.age = age
        self.city = city
        self.bio = bio
        self.avatar = avatar
        self.birthdate = birthdate
        self.hobbies = hobbies
        self.onboardingPhase = onboardingPhase
        self.favorites = favorites
        self.canPrivateChat = canPrivateChat
        self.isInvisibleUser = isInvisibleUser
        self.isParent = isParent
        self.children = children
    }

    init?(snapshot: DataSnapshot, completionHandler: @escaping ((UserProfile?) -> Void)) {
        guard
            let value = snapshot.value as? [String: AnyObject],
            let id = value["id"] as? String,
            let firstName = value["firstName"] as? String,
            let lastName = value["lastName"] as? String,
            let age = UserProfile.calculateAge(birthdate: value["birthdate"] as? String),
            let birthdate = value["birthdate"] as? String,
            let city = value["city"] as? String,
            let bio = value["bio"] as? String,
            let avatar = value["avatar"] as? String,
            let onboardingPhaseAsString = value["onboardingPhase"] as? String,
            let onboardingPhase = OnboardingPhase(rawValue: onboardingPhaseAsString)
        else {
            print("\(NomiError.guardError("UserProfile with completion handler -> init?(snapshot: \(snapshot))"))")
            return nil
        }
        let canPrivateChat = (value["canPrivateChat"] as? Bool) ?? false
        let isInvisibleUser = (value["isInvisibleUser"] as? Bool) ?? false
        let hobbies = (value["hobbies"] as? [String]) ?? []
        let favorites = (value["favorites"] as? [String]) ?? []
        let children = (value["children"] as? [String]) ?? []
        let isParent = (value["isParent"] as? Bool) ?? false

        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.age = age
        self.city = city
        self.bio = bio
        self.birthdate = birthdate
        self.avatar = avatar
        self.hobbies = hobbies
        self.onboardingPhase = onboardingPhase
        self.favorites = favorites
        self.canPrivateChat = canPrivateChat
        self.isInvisibleUser = isInvisibleUser
        self.isParent = isParent
        self.children = children

        let encryptionAPI = EncryptionAPI()
        var user = UserProfile(id: id,
                               firstName: firstName,
                               lastName: lastName,
                               age: age,
                               birthdate: birthdate,
                               city: city,
                               bio: bio,
                               avatar: avatar,
                               hobbies: hobbies,
                               blocked: false,
                               onboardingPhase: onboardingPhase,
                               favorites: favorites,
                               canPrivateChat: canPrivateChat,
                               isInvisibleUser: isInvisibleUser,
                               isParent: isParent,
                               children: children)

        let postMessage = encryptionAPI.postString(from: ["firstName": firstName, "lastName": lastName, "city": city, "bio": bio, "hobbies": hobbies, "children": children])

        encryptionAPI.apiCall(apiRoute: "/decrypt", httpMethod: "POST", postString: postMessage) { result in
            switch result {
            case .success(let response):
                guard let responseDict = response["data"] as? [String: Any],
                    let firstName = responseDict["firstName"] as? String,
                    let lastName = responseDict["lastName"] as? String,
                    let bio = responseDict["bio"] as? String,
                    let city = responseDict["city"] as? String else {
                        return completionHandler(nil)
                }
                let hobbiesDecrypt = responseDict["hobbies"] as? [String: Any] ?? [:]
                let childrenDecrypt = responseDict["children"] as? [String: Any] ?? [:]
                let hobbyStrings = hobbiesDecrypt.compactMap { $0.value as? String }
                let childrenStrings = childrenDecrypt.compactMap { $0.value as? String}

                user.firstName = firstName
                user.lastName = lastName
                user.city = city
                user.bio = bio
                user.hobbies = hobbyStrings
                user.children = childrenStrings

                completionHandler(user)
            case .failure(let error):
                print("Error decrypting message: \(error)")

                completionHandler(user)
            }
        }

    }

    mutating func next() {
        switch onboardingPhase {
        case .welcomeSetup:
            onboardingPhase = .changePassword
        case .changePassword:
            onboardingPhase = .personalInfo
        case .personalInfo:
            onboardingPhase = .welcomeReady
        case .welcomeReady:
            onboardingPhase = .completed
        case .completed:
            return
        }
    }

    static func calculateAge(birthdate: String?) -> Int? {
        if birthdate == nil {
            return nil
        }

        let dateformatter = DateFormatter()
        dateformatter.dateFormat = "yyyy/MM/dd"
        let birthdateFormatted = dateformatter.date(from: birthdate!)
        let currentDate = Date()

        if birthdateFormatted == nil {
            return nil
        }

        let calendar = Calendar.current
        let agecomponents = calendar.dateComponents([.year], from: birthdateFormatted!, to: currentDate)
        if agecomponents.year! < 0 {
            return 0
        }
        return agecomponents.year!
    }

    func toAnyObject() -> Any {
        return [
            "id": id,
            "firstName": firstName,
            "lastName": lastName,
            "age": age,
            "canPrivateChat": canPrivateChat,
            "isInvisibleUser": isInvisibleUser,
            "birthdate": birthdate,
            "city": city,
            "bio": bio,
            "avatar": avatar,
            "hobbies": hobbies,
            "onboardingPhase": onboardingPhase.rawValue,
            "isParent": isParent,
            "children": children
        ]
    }
}

extension UserProfile {

    mutating func update(_ userProfile: UserProfile) {
        self.firstName = userProfile.firstName
        self.lastName = userProfile.lastName
        self.age = userProfile.age
        self.city = userProfile.city
        self.birthdate = userProfile.birthdate
        self.bio = userProfile.bio
        self.avatar = userProfile.avatar
        self.hobbies = userProfile.hobbies
        self.canPrivateChat = userProfile.canPrivateChat
        self.isInvisibleUser = userProfile.isInvisibleUser
        self.onboardingPhase = userProfile.onboardingPhase
        self.isParent = userProfile.isParent
        self.children = userProfile.children
    }
}
