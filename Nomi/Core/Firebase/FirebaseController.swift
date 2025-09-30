import Foundation
import Firebase

// swiftlint:disable file_length
class FirebaseController: ObservableObject {

    // MARK: Type aliases
    typealias ObserveCompletion = (DataSnapshot) -> Void
    typealias CreateChannelCompletion = (Result<Channel, Error>) -> Void
    typealias CreateGroupChannelCompletion = (Result<GroupChannel, Error>) -> Void
    typealias AddUserChannelCompletion = (Error?) -> Void
    typealias FetchUserProfilesCompletion = () -> Void

    // MARK: Properties
    weak var appState: AppState?
    private var ref = Database.database().reference()
    private var observedEndpoints: [String] = []

    private var usersDbPath = "users"
    private var userChannelDbPath = "user-channel"
    private var channelsDbPath = "channels"
    private var generalChannelDbPath = "general-channel"
    private var generalChannelParentDbPath = "general-channel-parent"
    private var groupChannelsDbPath = "group-channels"
    private var channelRequestsDbPath = "channel-requests"
    private var messagesDbPath = "messages"
    private var eventsDbPath = "events"
    private var reportsDbPath = "reports"
    private var blocksDbPath = "blocks"
    private var biebDbPath = "bieb"

    // MARK: Functions
    private func observe(endpoint: String, event: DataEventType = .value, completion: @escaping ObserveCompletion) {
        ref.child(endpoint).observe(event, with: completion)
        addObserveEndpoint(endpoint)
    }

    private func addObserveEndpoint(_ endpoint: String) {
        observedEndpoints.append(endpoint)
    }

    private func removeNotificationToken() {
        guard
            let appState = appState,
            let userProfile = appState.userProfile
        else {
            return print(NomiError.guardError("FirebaseController -> removeNotificationToken()"))
        }

        ref.child("users/\(userProfile.id)/notificationTokens/\(AppDelegate.shared!.notificationToken)").removeValue()
    }

    func unbind() {
        for endpoint in observedEndpoints {
            ref.child(endpoint).removeAllObservers()
        }
    }

    func listen() async {
        observeGroupChannels()
        observeChannels()
        observeCurrentUserProfile()
        await observeGeneralChannel()
        observeUserProfiles()
        observeEvents()
        observeReports()
        observeBlocks()
        observeBieb()
    }

    func signOut() {
        unbind()
        removeNotificationToken()
        try? Auth.auth().signOut()
    }
}

// MARK: UserProfile -> users
extension FirebaseController {

    func fetchUserProfile(_ completion: @escaping FetchUserProfilesCompletion) {
        guard
            let appState = appState,
            let user = appState.user
        else { return print(NomiError.guardError("FirebaseController -> fetchUserProfile()")) }

        ref.child("\(usersDbPath)/\(user.uid)").observeSingleEvent(of: .value) { [weak self] snapshot in
            guard
                let self = self,
                let appState = self.appState
            else {
                print(NomiError.guardError("FirebaseController -> getGroupChannel() -> observeSingleEvent()"))
                return
            }

            if (snapshot.value as? NSDictionary) != nil {
                let userProfile = UserProfile(snapshot: snapshot)
                appState.userProfile = userProfile

                if userProfile == nil {
                    ref.child("\(usersDbPath)/\(user.uid)").removeValue()
                    self.signOut()
                }

            } else {
                appState.userProfile = UserProfile(id: user.uid)
            }

            completion()
        }
    }

    private func observeCurrentUserProfile() {
        func completionHandler(forEvent: DataEventType) -> ObserveCompletion {
            return { [weak self] _ in
                guard let self = self,
                      let appState = self.appState
                else {
                    print(NomiError.guardError("FirebaseController -> observeCurrentUserProfile()"))
                    return
                }

                self.fetchUserProfile {
                    if appState.userProfile?.firstName == "" {
                        self.signOut()
                    }
                }
            }
        }

        observe(endpoint: "\(usersDbPath)/\(FirebaseUserService.shared.getUid())", event: .childAdded, completion: completionHandler(forEvent: .childAdded))
        observe(endpoint: "\(usersDbPath)/\(FirebaseUserService.shared.getUid())", event: .childChanged, completion: completionHandler(forEvent: .childChanged))
        observe(endpoint: "\(usersDbPath)/\(FirebaseUserService.shared.getUid())", event: .childRemoved, completion: completionHandler(forEvent: .childRemoved))
    }

    private func observeReports() {
        func completionHandler(forEvent: DataEventType) -> ObserveCompletion {
            return { [weak self] snapshot in
                guard
                    let self = self,
                    let appState = self.appState,
                    let userProfile = appState.userProfile,
                    let snapshotReport = Report(snapshot: snapshot)
                else {
                    print(NomiError.guardError("FirebaseController -> observeReports()"))
                    return
                }

                if userProfile.id == snapshotReport.reported_by {
                    appState.add(report: snapshotReport)
                }
            }
        }

        observe(endpoint: reportsDbPath, event: .childAdded, completion: completionHandler(forEvent: .childAdded))
    }

    private func observeBieb() {
        func completionHandler(forEvent: DataEventType) -> ObserveCompletion {
            return { [weak self] snapshot in
                guard
                    let self = self,
                    let appState = self.appState,
                    let userProfile = appState.userProfile,
                    let snapShotBieb = InfoCategory(snapshot: snapshot)
                else {
                    print(NomiError.guardError("FirebaseController -> observeBieb()"))
                    return
                }
                appState.add(bieb: snapShotBieb)
            }
        }

        observe(endpoint: biebDbPath, event: .childAdded, completion: completionHandler(forEvent: .childAdded))
    }

    private func observeBlocks() {
        func completionHandler(forEvent: DataEventType) -> ObserveCompletion {
            return { [weak self] snapshot in
                guard
                    let self = self,
                    let appState = self.appState,
                    let userProfile = appState.userProfile,
                    let snapshotBlock = Block(snapshot: snapshot)
                else {
                    print(NomiError.guardError("FirebaseController -> observeBlocks()"))
                    return
                }

                if userProfile.id == snapshotBlock.blocked_by {
                    if forEvent == .childAdded {
                        appState.addHasBlocked(block: snapshotBlock)
                    } else if forEvent == .childChanged {
                        appState.updateHasBlocked(block: snapshotBlock)
                    } else if forEvent == .childRemoved {
                        appState.removeHasBlocked(block: snapshotBlock)
                    }
                } else if userProfile.id == snapshotBlock.blocked {
                    if forEvent == .childAdded {
                        appState.addIsBlocked(block: snapshotBlock)
                    } else if forEvent == .childChanged {
                        appState.updateIsBlocked(block: snapshotBlock)
                    } else if forEvent == .childRemoved {
                        appState.removeIsBlocked(block: snapshotBlock)
                    }
                }
            }
        }

        observe(endpoint: blocksDbPath, event: .childAdded, completion: completionHandler(forEvent: .childAdded))
        observe(endpoint: blocksDbPath, event: .childChanged, completion: completionHandler(forEvent: .childChanged))
        observe(endpoint: blocksDbPath, event: .childRemoved, completion: completionHandler(forEvent: .childRemoved))
    }

    private func observeUserProfiles() {
        func completionHandler(forEvent: DataEventType) -> ObserveCompletion {
            return { [weak self] snapshot in
                guard
                    let self = self,
                    let appState = self.appState,
                    let userProfile = appState.userProfile
                else {
                    print(NomiError.guardError("FirebaseController -> observerUserProfiles()"))
                    return
                }

                UserProfile(snapshot: snapshot) { snapshotUserProfile in
                    if var profile = snapshotUserProfile {
                        if userProfile.id != profile.id && profile.onboardingPhase == .completed {
                            DispatchQueue.main.async {
                                if forEvent == .childAdded {
                                    appState.add(userProfile: profile)
                                } else if forEvent == .childChanged {
                                    appState.update(userProfile: profile)
                                } else if forEvent == .childRemoved {
                                    appState.remove(userProfile: profile)
                                }
                            }
                        }
                    }
                }
            }
        }

        observe(endpoint: usersDbPath, event: .childAdded, completion: completionHandler(forEvent: .childAdded))
        observe(endpoint: usersDbPath, event: .childChanged, completion: completionHandler(forEvent: .childChanged))
        observe(endpoint: usersDbPath, event: .childRemoved, completion: completionHandler(forEvent: .childRemoved))
    }

    func updateUserProfile() {
        guard
            let appState = self.appState,
            let user = appState.user,
            let userProfile = appState.userProfile
        else { return print(NomiError.guardError("FirebaseController -> updateUserProfile()")) }

        ref.child("\(usersDbPath)/\(user.uid)").setValue(userProfile.toAnyObject()) { error, _ in
            if let error = error {
                print(error.localizedDescription)
            }
        }
    }

    func addUserToGeneral() async {
        guard let currentUser = await FirebaseController.fetchCurrentUser() else {
            print("No current user found")
            return
        }

        let pathToObserve = currentUser.isParent ? generalChannelParentDbPath : generalChannelDbPath

        guard
            let appState = self.appState,
            let userProfile = appState.userProfile
        else { return print(NomiError.guardError("FirebaseController -> addUserToGeneral()")) }

        self.addUserChannel(forUserId: userProfile.id,
                            channelId: pathToObserve,
                            value: UserProfile.InvitePhase.general) { error in
            if let error = error {
                return print(error.localizedDescription)
            }
        }
    }
}

// MARK: UserChannel(s) -> user-channel
extension FirebaseController {
    private func observeChannels() {
        guard
            let appState = appState,
            let user = appState.user
        else { return print(NomiError.guardError("FirebaseController -> observeChannels()")) }

        let completionHandler: ObserveCompletion = { [weak self] snapshot in
            guard
                let self = self,
                let invitePhaseAsString = snapshot.value as? String,
                let invitePhase = UserProfile.InvitePhase(rawValue: invitePhaseAsString)
            else {
                print(NomiError.guardError("FirebaseController -> observeChannels() -> .childAdded/.childChanged"))
                return
            }

            if invitePhase == .privateChat {
                self.getChannel(forChannelId: snapshot.key)
            } else if invitePhase == .accepted {
                self.getGroupChannel(forChannelId: snapshot.key)
            } else if invitePhase == .general {
                Task {
                    await self.getGeneralChannel(forChannelId: snapshot.key)
                }
            } else if invitePhase == .invited {
                appState.add(invite: snapshot.key)
                self.getGroupChannel(forChannelId: snapshot.key)
            }
        }

        observe(endpoint: "\(userChannelDbPath)/\(user.uid)", event: .childAdded, completion: completionHandler)
        observe(endpoint: "\(userChannelDbPath)/\(user.uid)", event: .childChanged, completion: completionHandler)
        observe(endpoint: "\(userChannelDbPath)/\(user.uid)", event: .childRemoved) { snapshot in
            guard
                let invitePhaseAsString = snapshot.value as? String,
                let invitePhase = UserProfile.InvitePhase(rawValue: invitePhaseAsString)
            else { return print(NomiError.guardError("FirebaseController -> observeChannels() -> .childRemoved")) }

            if invitePhase == .privateChat {
                appState.remove(channelId: snapshot.key)
            } else if invitePhase == .accepted {
                appState.remove(groupChannelId: snapshot.key)
            } else if invitePhase == .general {
                appState.removeGeneralChannel()
            } else if invitePhase == .invited {
                appState.remove(invite: snapshot.key)
            }
        }
    }

    func addUserChannel(forUserId: String,
                        channelId: String,
                        value: UserProfile.InvitePhase,
                        _ completion: @escaping AddUserChannelCompletion) {
        ref.child("\(userChannelDbPath)/\(forUserId)/\(channelId)").setValue(value.rawValue) { error, _ in
            completion(error)
        }
    }

    func removeUserChannel(forUserId: String,
                                   channelId: String,
                                   _ completion: @escaping AddUserChannelCompletion) {
        ref.child("\(userChannelDbPath)/\(forUserId)/\(channelId)").removeValue { error, _ in
            completion(error)
        }
    }
}

// MARK: Channel(s) -> channels
extension FirebaseController {

    private func getChannel(forChannelId: String) {
        ref.child("\(channelsDbPath)/\(forChannelId)").observeSingleEvent(of: .value) { [weak self] snapshot in
            guard
                let self = self,
                let appState = self.appState,
                let channel = Channel(snapshot: snapshot)
            else {
                print(NomiError.guardError("FirebaseController -> getChannel(): snapshot.value not retrieved"))
                return
            }

            appState.add(channel: channel)
            self.observeMessages(forChannelId: channel.id)
        }
    }

    func createChannel(withUserId: String, _ completion: @escaping CreateChannelCompletion) {
        let databaseRef = ref.child("\(channelsDbPath)").childByAutoId()
        guard
            let appState = appState,
            let userProfile = appState.userProfile,
            let key = databaseRef.key
        else { return completion(.failure(NomiError.guardError("FirebaseController -> createChannel()"))) }

        if appState.channelExists(forUserId: withUserId) {
            return completion(.failure(NomiError.channelAlreadyExists))
        }

        let channel = Channel(id: key, users: [userProfile.id, withUserId])
        databaseRef.setValue(channel.toAnyObject(), withCompletionBlock: { [weak self] error, _ in
            guard let self = self
            else {
                completion(.failure(NomiError.guardError("FirebaseController -> createChannel() -> setValue()")))
                return
            }

            if let error = error {
                return completion(.failure(error))
            }

            self.addUserChannel(forUserId: userProfile.id, channelId: key, value: .privateChat) { error in
                if let error = error {
                    return completion(.failure(error))
                }

                self.addUserChannel(forUserId: withUserId, channelId: key, value: .privateChat) { error in
                    if let error = error {
                        return completion(.failure(error))
                    }

                    completion(.success(channel))
                }
            }
        })
    }
}

// MARK: GeneralChannel
extension FirebaseController {

    private func observeGeneralChannel() async {

        guard let currentUser = await FirebaseController.fetchCurrentUser() else {
            print("No current user found")
            return
        }

        let pathToObserve = currentUser.isParent ? generalChannelParentDbPath : generalChannelDbPath

        func completionHandler(forEvent: DataEventType) -> ObserveCompletion {
            return { [weak self] snapshot in
                guard
                    let self = self,
                    let appState = self.appState,
                    let channel = GroupChannel(snapshot: snapshot)
                else { return print(NomiError.guardError("FirebaseController -> observeGeneralChannel()"))}

                if forEvent == .value {
                    appState.add(generalChannel: channel)
                }
            }
        }

        observe(endpoint: pathToObserve,
                event: .value,
                completion: completionHandler(forEvent: .value))
    }

    static func fetchCurrentUser() async -> UserProfile? {
        guard let currentUserUID = Auth.auth().currentUser?.uid else {
                print("No authenticated user found")
                return nil
            }

            let ref = Database.database().reference()
            let userPath = "users/\(currentUserUID)"  // Adjust your user data path accordingly

            return await withCheckedContinuation { continuation in
                ref.child(userPath).observeSingleEvent(of: .value) { snapshot in
                    if let user = UserProfile(snapshot: snapshot) {
                        continuation.resume(returning: user)
                    } else {
                        print("Failed to decode user data from snapshot")
                        continuation.resume(returning: nil)
                    }
                } withCancel: { error in
                    print("Error fetching user data: \(error.localizedDescription)")
                    continuation.resume(returning: nil)
                }
            }
    }

    private func getGeneralChannel(forChannelId: String) async {
        guard let currentUser = await FirebaseController.fetchCurrentUser() else {
            print("No current user found")
            return
        }

        let pathToObserve = currentUser.isParent ? generalChannelParentDbPath : generalChannelDbPath

        ref.child("\(pathToObserve)").observeSingleEvent(of: .value) { [weak self] snapshot in
            guard
                let self = self,
                let appState = self.appState,
                let userProfile = appState.userProfile,
                let channel = GroupChannel(snapshot: snapshot)
            else {
                print(NomiError.guardError("FirebaseController -> getGroupChannel() -> observeSingleEvent()"))
                return
            }

            if !appState.generalChannelContains(userId: userProfile.id) {
                if let users = appState.addAndReturnUsersForGeneralChannel(userId: userProfile.id) {
                    self.ref.child("\(pathToObserve)/users").setValue(users)
                }
            }

            self.observeMessages(forChannelId: channel.id, isGeneral: true)
            appState.add(generalChannel: channel)
        }
    }
}

// MARK: GroupChannel(s) -> group-channels
extension FirebaseController {

    private func observeGroupChannels() {
        func completionHandler(forEvent: DataEventType) -> ObserveCompletion {
            return { [weak self] snapshot in
                guard
                    let self = self,
                    let appState = self.appState,
                    let channel = GroupChannel(snapshot: snapshot)
                else { return print(NomiError.guardError("FirebaseController -> observeGroupChannels()"))}

                if forEvent == .childAdded {
                    appState.add(groupChannelInfo: channel)
                } else if forEvent == .childChanged {
                    appState.update(groupChannelInfo: channel)
                } else if forEvent == .childRemoved {
                    appState.remove(groupChannelInfoId: snapshot.key)
                }
            }
        }

        observe(endpoint: groupChannelsDbPath,
                event: .childAdded,
                completion: completionHandler(forEvent: .childAdded))
        observe(endpoint: groupChannelsDbPath,
                event: .childChanged,
                completion: completionHandler(forEvent: .childChanged))
        observe(endpoint: groupChannelsDbPath,
                event: .childRemoved,
                completion: completionHandler(forEvent: .childRemoved))
    }

    private func getGroupChannel(forChannelId: String) {
        ref.child("\(groupChannelsDbPath)/\(forChannelId)").observeSingleEvent(of: .value) { [weak self] snapshot in
            guard
                let self = self,
                let appState = appState,
                let userProfile = appState.userProfile,
                let channel = GroupChannel(snapshot: snapshot)
            else {
                print(NomiError.guardError("FirebaseController -> getGroupChannel() -> observeSingleEvent()"))
                return
            }

            if channel.groupAdmin == userProfile.id {
                self.observeChannelRequests(forChannelId: channel.id)
            }

            appState.add(groupChannel: channel)
            self.observeMessages(forChannelId: channel.id, isGroup: true)
        }
    }

    func createGroupChannel(displayName: String,
                            description: String,
                            avatar: String,
                            withUserIds: [String],
                            _ completion: @escaping CreateGroupChannelCompletion) {
        let databaseRef = ref.child("\(groupChannelsDbPath)").childByAutoId()
        guard
            let appState = appState,
            let userProfile = appState.userProfile,
            let key = databaseRef.key
        else { return completion(.failure(NomiError.guardError("FirebaseController -> createGroupChannel()"))) }

        let groupChannel = GroupChannel(id: key,
                                        displayName: displayName,
                                        description: description,
                                        avatar: avatar,
                                        groupAdmin: userProfile.id,
                                        users: [userProfile.id])
        databaseRef.setValue(groupChannel.toAnyObject(), withCompletionBlock: { [weak self] error, _ in
            guard let self = self
            else {
                completion(.failure(NomiError.guardError("FirebaseController -> createGroupChannel() -> setValue()")))
                return
            }

            if let error = error {
                return completion(.failure(error))
            }

            self.addUserChannel(forUserId: userProfile.id, channelId: key, value: .accepted) { error in
                if let error = error {
                    return completion(.failure(error))
                }

                for userId in withUserIds {
                    self.addUserChannel(forUserId: userId, channelId: key, value: .invited) { error in
                        if let error = error {
                            return completion(.failure(error))
                        }

                        completion(.success(groupChannel))
                    }
                }
            }
        })
    }

    private func addUser(toGroupChannelId: String, userId: String) {
        if let appState = appState {
            appState.addUser(toGroupChannelId: toGroupChannelId, userId: userId)
            if let users = appState.getUsers(forGroupChannelId: toGroupChannelId) {
                ref.child("\(groupChannelsDbPath)/\(toGroupChannelId)/users").setValue(users)
            }
        }
    }

    func removeUser(fromGroupChannelId: String, userId: String) {
        let groupRef = ref.child("\(groupChannelsDbPath)/\(fromGroupChannelId)")
        let userChannelRef = ref.child("\(groupChannelsDbPath)/user-channel/\(userId)")

        groupRef.observeSingleEvent(of: .value) { [weak self] snapshot in
            guard let self = self else { return }

            guard let groupData = snapshot.value as? [String: Any] else {
                print("Error: Group data not found")
                return
            }

            guard let adminId = groupData["groupAdmin"] as? String else {
                print("Error: Admin ID not found in group data")
                return
            }

            guard var users = groupData["users"] as? [String] else {
                print("Error: Users list not found in group data")
                return
            }
            users.removeAll { $0 == userId }
            if let newAdminId = users.first {
                if userId == adminId {
                    groupRef.child("groupAdmin").setValue(newAdminId)
                }
                groupRef.child("users").setValue(users)
                self.removeUserChannel(forUserId: userId, channelId: fromGroupChannelId) { [weak self] error in
                    guard let self = self else { return }
                    if let error = error {
                        print(error)
                    }
                }
            } else {
                groupRef.removeValue { error, _ in
                    if let error = error {
                        print("Error deleting group: \(error.localizedDescription)")
                        return
                    }
                }
                self.removeChannelRequest(deleteWholeGroup: true, forChannelId: fromGroupChannelId, userId: userId) { [weak self] error in
                    guard let self = self else {return}
                    if let error = error {
                        print(error)
                    }
                }
                return
            }
        }
    }
}

// MARK: Channel-Requests
extension FirebaseController {

    private func observeChannelRequests(forChannelId: String) {
        let endpoint = "\(channelRequestsDbPath)/\(forChannelId)"

        observe(endpoint: endpoint, event: .childAdded) { [weak self] snapshot in
            guard
                let self = self,
                let appState = appState,
                let invitePhaseAsString = snapshot.value as? String,
                let invitePhase = UserProfile.InvitePhase(rawValue: invitePhaseAsString)
            else { return print(NomiError.guardError("FirebaseController -> observeChannelRequests()"))}

            if invitePhase == .requested {
                appState.add(request: snapshot.key, toGroupChannelId: forChannelId)
            }
        }

        observe(endpoint: endpoint, event: .childRemoved) { [weak self] snapshot in
            guard
                let self = self,
                let appState = self.appState
            else { return print(NomiError.guardError("FirebaseController -> observeChannelRequests()"))}

            appState.remove(request: snapshot.key, fromGroupChannelId: forChannelId)
        }
    }

    func sendChannelRequest(channelId: String, userId: String, value: UserProfile.InvitePhase) {
        ref.child("\(channelRequestsDbPath)/\(channelId)/\(userId)")
            .setValue(value.rawValue, withCompletionBlock: { error, _ in
                if let error = error {
                    print(error)
                }
            })
    }

    func inviteRequest(forGroupChannel: GroupChannel, userId: String) {
        if !forGroupChannel.users.contains(userId) {
            ref.child("\(channelRequestsDbPath)/\(forGroupChannel.id)/\(userId)")
                .setValue(UserProfile.InvitePhase.invited.rawValue) { [weak self] error, _ in
                    guard let self = self else { return }

                    if let error = error {
                        print(error)
                    } else {
                        self.addUserChannel(forUserId: userId,
                                            channelId: forGroupChannel.id,
                                            value: UserProfile.InvitePhase.invited) { error in
                            if let error = error {
                                print(error)
                            }
                        }
                    }
                }
        }
    }

    func approveRequest(forChannelId: String, userId: String) {
        ref.child("\(channelRequestsDbPath)/\(forChannelId)/\(userId)").removeValue { [weak self] error, _ in
            guard let self = self else { return }

            if let error = error {
                print(error)
            } else {
                self.addUserChannel(forUserId: userId,
                                    channelId: forChannelId,
                                    value: .accepted) { error in
                    if let error = error {
                        print(error)
                    } else {
                        self.addUser(toGroupChannelId: forChannelId, userId: userId)
                    }
                }
            }
        }
    }

    func removeChannelRequest(deleteWholeGroup: Bool, forChannelId: String, userId: String, completion: @escaping (Error?) -> Void) {
        var channelRequestRef = ref.child("\(channelRequestsDbPath)/\(forChannelId)/\(userId)")
        if deleteWholeGroup {
            channelRequestRef = ref.child("\(channelRequestsDbPath)/\(forChannelId)")
        }

        channelRequestRef.removeValue { [weak self] error, _ in
            guard let self = self else { return }

            if let error = error {
                print(error)
            } else {
                self.removeUserChannel(forUserId: userId, channelId: forChannelId) { error in
                    if let error = error {
                        print(error)
                    }
                }
            }
        }
    }
}

// MARK: Message(s) -> messages
extension FirebaseController {

    private func observeMessages(forChannelId: String, isGroup: Bool = false, isGeneral: Bool = false) {
        let endpoint = "\(messagesDbPath)/\(forChannelId)"
        let newRef = ref.child(endpoint)
        let query = newRef.queryOrdered(byChild: "timestamp")

        Task {
            do {
                var newestMessages: [Message] = []
                let snapshot: DataSnapshot?

                if isGeneral {
                    snapshot = try await query.queryLimited(toLast: 50).getData()
                } else {
                    snapshot = try await newRef.queryLimited(toLast: 50).getData()
                }

                guard let snapshots = snapshot?.children.allObjects as? [DataSnapshot] else {
                    print("No snapshots found for channelId: \(forChannelId)")
                    return
                }

                for snapshot in snapshots {
                    if let message = Message(snapshot: snapshot) {
                        newestMessages.append(message)
                    } else {
                        print("Failed to initialize message from snapshot: \(snapshot)")
                    }
                }
                DispatchQueue.main.async {
                    if isGroup {
                        self.appState?.groupChannels[forChannelId]?.addMessageDirectLoad(messages: newestMessages)
                    } else if isGeneral {
                        self.appState?.general?.addMessageDirectLoad(messages: newestMessages)
                    } else {
                        self.appState?.channels[forChannelId]?.addMessageDirectLoad(messages: newestMessages)
                    }
                }
            } catch {
                print("Failed to observe messages for channelId \(forChannelId): \(error)")
            }
        }
        if isGeneral {
            query.observe(.childAdded) {[weak self] snapshot in
                guard
                    let self = self,
                    let appState = self.appState
                else { return print(NomiError.guardError("FirebaseController -> observeMessages()")) }

                let message = Message(snapshot: snapshot)
                guard
                    message != nil
                else {
                    return print(NomiError.guardError("FirebaseController -> observeMessages()"))
                }

                DispatchQueue.main.async {
                    appState.addToGeneralChannel(message: message!)
                }
            }
        } else {
            newRef.observe(.childAdded) {[weak self] snapshot in
                guard
                    let self = self,
                    let appState = self.appState
                else { return print(NomiError.guardError("FirebaseController -> observeMessages()")) }

                let message = Message(snapshot: snapshot)
                guard
                    message != nil
                else {
                    return print(NomiError.guardError("FirebaseController -> observeMessages()"))
                }

                DispatchQueue.main.async {
                    if isGroup {
                        appState.add(message: message!, toGroupChannelId: forChannelId)
                    } else {
                        appState.add(message: message!, toChannelId: forChannelId)
                    }
                }
            }
        }

    }

    func sendMessage(toChannelId: String, message: String, imageURL: String? = nil, replyToMessageId: String? = nil) {
        let databaseRef = ref.child("\(messagesDbPath)/\(toChannelId)").childByAutoId()
        guard
            let appState = appState,
            let user = appState.user,
            let key = databaseRef.key
        else { return print(NomiError.guardError("FirebaseController -> sendMessage()")) }

        let timestamp = Date().timeIntervalSince1970

        if message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            var chatMessage = Message(id: key, senderId: user.uid, message: "", timestamp: Int(timestamp), reolyToMessageId: replyToMessageId)

            if let imageURL = imageURL {
                chatMessage.imageURL = imageURL
            }

            print("Message is empty, sending without encryption: ", chatMessage.message)

            databaseRef.setValue(chatMessage.toAnyObject(), withCompletionBlock: { error, _ in
                if let error = error {
                    print(error)
                }
            })
            return
        }

        let encryptionAPI = EncryptionAPI()
        var messageData = ["message": message]

        if let imageURL = imageURL {
            messageData["imageURL"] = imageURL
        }

        let chatMessage = encryptionAPI.postString(from: messageData)

        encryptionAPI.apiCall(apiRoute: "/encrypt", httpMethod: "POST", postString: chatMessage) { result in
            switch result {
            case .success(let response):
                guard let responseDict = response["data"] as? [String: String] else {
                    return
                }

                var chatMessage = Message(id: key, senderId: user.uid, message: responseDict["message"]!, timestamp: Int(timestamp), replyToMessageId: replyToMessageId)

                if let imageURL = imageURL {
                    chatMessage.imageURL = imageURL
                }

                print("Message sent with encryption: ", chatMessage.message, " and imageURL: \(String(describing: imageURL))")

                databaseRef.setValue(chatMessage.toAnyObject(), withCompletionBlock: { error, _ in
                    if let error = error {
                        print(error)
                    }
                })
            case .failure(let error):
                print("Encryption failed: \(error)")
            }
        }
    }

    func uploadImage(toChannelId: String, imageData: Data, targetWidth: CGFloat, replyToMessageId: String? = nil, completion: @escaping (String?) -> Void) {
        guard let originalImage = UIImage(data: imageData) else {
            print("Failed to convert imageData to UIImage")
            completion(nil)
            return
        }

        let originalWidth = originalImage.size.width
        let originalHeight = originalImage.size.height

        let targetWidth: CGFloat = 750
        let aspectRatio = originalHeight / originalWidth
        let targetHeight = targetWidth * aspectRatio

        let resizedImage = resizeImage(image: originalImage, targetSize: CGSize(width: targetWidth, height: targetHeight))

        guard let compressedImageData = resizedImage.jpegData(compressionQuality: 0.5) else {
            print("Failed to compress image")
            completion(nil)
            return
        }

        let storageRef = Storage.storage().reference().child("chat_images/\(toChannelId)/\(UUID().uuidString).jpg")

        storageRef.putData(compressedImageData, metadata: nil) { _, error in
            if let error = error {
                print("Failed to upload image: \(error.localizedDescription)")
                completion(nil)
                return
            }

            storageRef.downloadURL { url, error in
                if let error = error {
                    print("Failed to get download URL: \(error.localizedDescription)")
                    completion(nil)
                } else if let url = url {
                    completion(url.absoluteString)
                }
            }
        }
    }

    func resizeImage(image: UIImage, targetSize: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}

extension FirebaseController {
    private func observeEvents() {
        func completionHandler(forEvent: DataEventType) -> ObserveCompletion {
            return { [weak self] snapshot in
                guard
                    let self = self,
                    let appState = self.appState,
                    let event = Event(snapshot: snapshot)
                else { return print(NomiError.guardError("FirebaseController -> observeEvents()"))}

                if forEvent == .childAdded {
                    appState.add(event: event)
                } else if forEvent == .childChanged {
                    appState.update(event: event)
                } else if forEvent == .childRemoved {
                    appState.remove(event: snapshot.key)
                }
            }
        }

        observe(endpoint: eventsDbPath,
                event: .childAdded,
                completion: completionHandler(forEvent: .childAdded))
        observe(endpoint: eventsDbPath,
                event: .childChanged,
                completion: completionHandler(forEvent: .childChanged))
        observe(endpoint: eventsDbPath,
                event: .childRemoved,
                completion: completionHandler(forEvent: .childRemoved))
    }
}
// swiftlint:enable file_length
