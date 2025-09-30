import FirebaseAuth
import Combine
import SwiftUI
import OrderedCollections

class AppState: ObservableObject {

    var firebaseController: FirebaseController?
    var handle: AuthStateDidChangeListenerHandle?

    @Published var user: User?
    @Published var userProfile: UserProfile?
    @Published var userProfiles: OrderedDictionary<String, UserProfile> = [:]

    @Published var channels: OrderedDictionary<String, Channel> = [:]
    @Published var groupChannels: OrderedDictionary<String, GroupChannel> = [:]
    @Published var groupChannelsInfo: OrderedDictionary<String, GroupChannel> = [:]
    @Published var invites: [String] = []
    @Published var general: GroupChannel?

    @Published var events: OrderedDictionary<String, Event> = [:]
    @Published var infoChildren: [InfoCategory] = []

    @Published var isBlocked: OrderedDictionary<String, Block> = [:]
    @Published var hasBlocked: OrderedDictionary<String, Block> = [:]
    @Published var isReported: OrderedDictionary<String, Report> = [:]

    @Published var authToken: String?

    func listen() {
        handle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard
                let self = self,
                let firebaseController = self.firebaseController
            else {
                print(NomiError.guardError("AppState -> listen() -> addStateDidChangeListener"))
                return
            }

            if let user = user {
                self.user = user
                firebaseController.fetchUserProfile {
                    Task {
                        await firebaseController.listen()
                    }
                }
            } else {
                print("No user logged in.")
                self.user = nil
                firebaseController.unbind()
                self.clear()
            }
        }
    }

    private func clear() {
        user = nil
        userProfile = nil
        userProfiles.removeAll()
        channels.removeAll()
        groupChannels.removeAll()
        groupChannelsInfo.removeAll()
        invites.removeAll()
        general = nil

    }

    func unbind() {
        guard let firebaseController = firebaseController
        else { return }

        firebaseController.unbind()
        clear()

        if let handle = handle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }

    deinit {
        unbind()
    }
}

// MARK: UserProfiles
extension AppState {
    func avatar(forUserProfile: UserProfile) -> String {
        return (forUserProfile != nil) ? forUserProfile.avatar : "single_user"
    }

    func add(userProfile: UserProfile) {
        self.userProfiles[userProfile.id] = userProfile
    }

    func update(userProfile: UserProfile) {
        self.userProfiles[userProfile.id]?.update(userProfile)
    }

    func remove(userProfile: UserProfile) {
        self.userProfiles.removeValue(forKey: userProfile.id)
    }

    func description(forUserProfile: UserProfile) -> String {
        return "\(forUserProfile.age) jaar | \(forUserProfile.hobbies.joined(separator: ", "))"
    }

    static func calculateAge(from birthdateString: String) -> Int? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")

        guard let birthdate = dateFormatter.date(from: birthdateString) else { return nil }

        let calendar = Calendar.current
        let ageComponents = calendar.dateComponents([.year], from: birthdate, to: Date())
        return ageComponents.year
    }

    func isCurrentUser(forUserId: String) -> Bool {
        guard let userProfile = userProfile
        else {
            print(NomiError.guardError("AppState -> isCurrentUser(forUserId)"))
            return false
        }
        return userProfile.id == forUserId
    }

    func userProfile(forUserId: String) -> UserProfile? {
        return userProfiles[forUserId]
    }

    func userName(forUserId: String) -> String {
        return userProfiles[forUserId]?.firstName ?? NSLocalizedString("Gebruiker", comment: "User")
    }

    func isParent(forUserId: String) -> Bool {
        return userProfiles[forUserId]?.isParent ?? false
    }

    func checkIsParent (userId: String) -> Bool {
        let user: UserProfile? = userProfiles[userId]
        let currentUser: UserProfile? = userProfile
        if let currentUser = currentUser, let user = user {
            if currentUser.isParent {
                if currentUser.isParent == user.isParent {
                    return true
                }

                return false
            } else {
                return !user.isParent
            }
        }
        return false
    }
}

// MARK: Channels
extension AppState {
    func add(channel: Channel) {
        self.channels[channel.id] = channel
    }

    func add(message: Message, toChannelId: String) {
        self.channels[toChannelId]?.add(message: message)
    }

    func remove(channelId: String) {
        self.channels.removeValue(forKey: channelId)
    }

    func avatar(forChannel: Channel) -> String {
        guard
            let userProfile = self.userProfile,
            let userId = forChannel.users.first(where: { $0 != userProfile.id }),
            let otherUserProfile = userProfiles[userId]
        else { return "single_user" }
        return otherUserProfile.avatar
    }

    func displayName(forChannel: Channel) -> String {
        guard
            let userProfile = self.userProfile,
            let userId = forChannel.users.first(where: { $0 != userProfile.id }),
            let otherUserProfile = userProfiles[userId]
        else { return "laden..." }
        return otherUserProfile.firstName
    }

    func latestMessageSendTimestamp(forChannel: Channel) -> Int {
        guard let message = forChannel.messages.first else { return forChannel.createdAt }
        return message.timestamp
    }

    func channelExists(forUserId: String) -> Bool {
        return channels.first(where: { $0.value.users.contains(where: { $0 == forUserId }) }) != nil
    }

    func getChannel(forUserId: String) -> Channel? {
        guard let channel = channels.first(where: { $0.value.users.contains(where: { $0 == forUserId }) })
        else { return nil }
        return channel.value
    }

    func getChannel(forChannelId: String) -> Channel? {
        guard let channel = channels.first(where: { $0.key == forChannelId })
        else { return nil }
        return channel.value
    }
}

// MARK: GeneralChannel
extension AppState {
    func add(generalChannel: GroupChannel) {
        self.general = generalChannel
        self.groupChannels[generalChannel.id] = generalChannel

        self.general?.displayName = NSLocalizedString("chat_general_channel_header", comment: "")
        self.general?.description = NSLocalizedString("chat_general_channel_description", comment: "")
    }

    func addToGeneralChannel(message: Message) {
        self.general?.add(message: message)
    }

    func addUserToGeneralChannel(userId: String) {
        self.general?.add(user: userId)
    }

    func getUsersForGeneralChannel() -> [String]? {
        self.general?.users
    }

    func generalChannelContains(userId: String) -> Bool {
        self.general?.users.contains(userId) ?? false
    }

    func addAndReturnUsersForGeneralChannel(userId: String) -> [String]? {
        addUserToGeneralChannel(userId: userId)
        return getUsersForGeneralChannel()
    }

    func removeGeneralChannel() {
        self.general = nil
    }
}

// MARK: GroupChannels
extension AppState {
    func add(groupChannel: GroupChannel) {
        self.groupChannels[groupChannel.id] = groupChannel
    }

    func add(message: Message, toGroupChannelId: String) {
        self.groupChannels[toGroupChannelId]?.add(message: message)
    }

    func add(request: String, toGroupChannelId: String) {
        self.groupChannels[toGroupChannelId]?.add(request: request)
    }

    func addUser(toGroupChannelId: String, userId: String) {
        self.groupChannels[toGroupChannelId]?.add(user: userId)
    }

    func getUsers(forGroupChannelId: String) -> [String]? {
        self.groupChannels[forGroupChannelId]?.users
    }

    func removeUser(fromGroupChannelId: String, userId: String) {
        self.groupChannels[fromGroupChannelId]?.remove(user: userId)
    }

    func remove(request: String, fromGroupChannelId: String) {
        self.groupChannels[fromGroupChannelId]?.remove(request: request)
    }

    func getGroupChannel(forGroupChannelId: String) -> GroupChannel? {
        guard let groupChannel = groupChannels.first(where: { $0.key == forGroupChannelId })
        else { return nil }

        return groupChannel.value
    }

    func latestMessageSendTimestamp(forGroupChannel: GroupChannel) -> Int {
        guard let message = forGroupChannel.messages.first else { return forGroupChannel.createdAt }
        return message.timestamp
    }

    func remove(groupChannelId: String) {
        self.groupChannels.removeValue(forKey: groupChannelId)
    }
}

// MARK: Invites
extension AppState {
    func add(invite: String) {
        invites.append(invite)
    }

    func remove(invite: String) {
        if let index = invites.firstIndex(of: invite) {
            invites.remove(at: index)
        }
    }
}

// MARK: GroupChannels-Info
extension AppState {
    func add(groupChannelInfo: GroupChannel) {
        groupChannelsInfo[groupChannelInfo.id] = groupChannelInfo
    }

    func update(groupChannelInfo: GroupChannel) {
        groupChannels[groupChannelInfo.id]?.update(groupChannelInfo)
        groupChannelsInfo[groupChannelInfo.id]?.update(groupChannelInfo)
    }

    func remove(groupChannelInfoId: String) {
        self.groupChannelsInfo.removeValue(forKey: groupChannelInfoId)
    }

    func get(groupChannelInfoId: String) -> GroupChannel? {
        return self.groupChannelsInfo[groupChannelInfoId]
    }
    func getGroupAdminId(groupChannelInfoId: String) -> String? {
        return self.groupChannelsInfo[groupChannelInfoId]?.groupAdmin
    }

}

// MARK: Events
extension AppState {
    func hasEventPassed(event: Event) -> Bool {
        return "\(NSDate().timeIntervalSince1970)" > event.endTime
    }

    func add(event: Event) {
        if !hasEventPassed(event: event) {
            events[event.id] = event
        }
    }

    func update(event: Event) {
        events[event.id]?.update(event)
    }

    func remove(event: String) {
        self.events.removeValue(forKey: event)
    }
}

// MARK: Block
extension AppState {
    func addIsBlocked(block: Block) {
        self.isBlocked[block.blocked_by] = block
    }

    func addHasBlocked(block: Block) {
        self.hasBlocked[block.blocked] = block
    }

    func removeIsBlocked(block: Block) {
        self.isBlocked.removeValue(forKey: block.blocked_by)
    }

    func removeHasBlocked(block: Block) {
        self.hasBlocked.removeValue(forKey: block.blocked)
    }

    func getIsBlocked(userId: String) -> Block? {
        return self.isBlocked[userId]
    }

    func getHasBlocked(userId: String) -> Block? {
        return self.hasBlocked[userId]
    }

    func updateIsBlocked(block: Block) {
        self.isBlocked[block.blocked_by]?.update(block)
    }

    func updateHasBlocked(block: Block) {
        self.hasBlocked[block.blocked]?.update(block)
    }

}

// MARK: Report
extension AppState {
    func add(report: Report) {
        self.isReported[report.reported] = report
    }

    func getIsReported(userId: String) -> Report? {
        return self.isReported[userId]
    }
}

// MARK: Bieb
extension AppState {
    func add(bieb: InfoCategory) {
        if !(self.infoChildren.contains(where: { $0.id == bieb.id })) {
            self.infoChildren.append(bieb)
        }
    }
}
