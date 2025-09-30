import SwiftUI
import FirebaseStorage
import FirebaseDatabase

class ChatController: ObservableObject {

    // MARK: Properties
    var appState: AppState?
    var firebaseController: FirebaseController?
    var navigationManager: NavigationManager?
    var chatsViewModel: ChatsViewModel?

    private var keyboardObserver: NSObjectProtocol?

    // MARK: ChatView Properties
    @Published var message = ""
    @Published var scrollToBottom = false
    @Published var showCreateChannelAlert = false

    // MARK: CreateChatView Properties
    @Published var createNewChat = false
    @Published var errorMessage = ""
    @Published var alertItem: UserProfile?
    @Published var usersSelected = true

    // MARK: CreateGroupChatView Properties
    @Published var groupAlertItem: GroupChannel?

    @Published var selectedAvatar: String?
    @Published var selectedUsers: [UserProfile] = []
    @Published var groupDisplayName: String = ""
    @Published var groupDescription: String = ""

    @Published var showAvatarPicker = false
    @Published var showGroupDetailView = false

    // MARK: GroupChatView Properties
    @Published var showGroupDetails = false

    // MARK: GroupChatDetailView Properties
    @Published var showAddUsers = false

    func reset() {
        selectedUsers = []
        selectedAvatar = "default_avatar"
        groupDisplayName = ""
        groupDescription = ""
        errorMessage = ""
        showGroupDetailView = false
        usersSelected = true
    }

    func dismiss() {
        showAddUsers = false
        createNewChat = false
        reset()
    }
}

// MARK: ChatOverviewView
extension ChatController {

    func acceptInvite(forGroupId: String) {
        guard
            let appState = appState,
            let firebaseController = firebaseController,
            let userProfile = appState.userProfile
        else { return print(NomiError.guardError("ChatController -> acceptInvite()")) }

        DispatchQueue.main.async {
            firebaseController.approveRequest(forChannelId: forGroupId, userId: userProfile.id)
            appState.remove(invite: forGroupId)
        }
    }

    func declineInvite(forGroupId: String) {
        guard
            let appState = appState,
            let firebaseController = firebaseController,
            let userProfile = appState.userProfile
        else { return print(NomiError.guardError("ChatController -> declineInvite()")) }

        firebaseController.removeChannelRequest(deleteWholeGroup: false, forChannelId: forGroupId, userId: userProfile.id) { error in
            if let error = error {
                print("Error removing channel request: \(error.localizedDescription)")
            }
        }
        DispatchQueue.main.async {
            appState.remove(invite: forGroupId)
            appState.groupChannels[forGroupId] = nil
        }
    }
}

// MARK: ChatView
extension ChatController {

    func sendMessage(toChannelId: String, imageData: Data? = ni, replyToMessageId: String? = nil ) {

        print("Send to channel: \(toChannelId)")

        guard let firebaseController = firebaseController else {
            return print(NomiError.guardError("ChatController -> sendMessage()"))
        }

        if let imageData = imageData {
            firebaseController.uploadImage(toChannelId: toChannelId, imageData: imageData, targetWidth: 500) { [weak self] imageURL in
                guard let self = self else { return }

                if let imageURL = imageURL {
                    firebaseController.sendMessage(toChannelId: toChannelId, message: self.message, imageURL: imageURL)
                } else {
                    print("Error: Image upload failed")
                    self.chatsViewModel?.clearReplyMode()
                }
                self.message = ""
            }
        } else if !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            firebaseController.sendMessage(toChannelId: toChannelId, message: message, imageURL: nil, replyToMessageId: replyToMessageId )
            self.message=""
            self.chatsViewModel?.clearReplyMode()
        }
    }

    private func sendMessageWithImageURL(toChannelId: String, imageURL: String, replyToMessageId: String? = nil) {
        guard let firebaseController = firebaseController else { return }

        firebaseController.sendMessage(toChannelId: toChannelId, message: message, imageURL: imageURL)
        self.message = ""
        self.chatsViewModel?.clearReplyMode()
    }

    func scrollToBottom(scrollView: ScrollViewProxy, toId: String, scrollWithAnimation: Bool = true) {
        DispatchQueue.main.async {
            if scrollWithAnimation {
                withAnimation {
                    scrollView.scrollTo(toId, anchor: .bottom)
                }
            } else {
                scrollView.scrollTo(toId, anchor: .top)
            }
        }
    }

    func addKeyboardObserver() {
        keyboardObserver = NotificationCenter.default.addObserver(forName: UIResponder.keyboardDidShowNotification,
                                                                  object: nil,
                                                                  queue: .main) { [weak self] _ in
            guard let self = self else { return print(NomiError.guardError("ChatController -> addKeyboardObserver()")) }
            self.scrollToBottom.toggle()
        }
    }

    func removeKeyboardObserver() {
        NotificationCenter.default.removeObserver(keyboardObserver as Any)
    }
}

// MARK: CreateChatView
extension ChatController {

    func openChannel(channelId: String) {
        if let navigationManager = navigationManager {
            navigationManager.currentChannelId = channelId
            navigationManager.currentChannelType = .privateChat
        }
    }

    func createChannel(_ userProfile: UserProfile) {
        guard let firebaseController = firebaseController
        else {
            print(NomiError.guardError("ChatController -> createChannel()"))
            return errorMessage = NomiError.channelNotCreated.localizedDescription
        }

        firebaseController.createChannel(withUserId: userProfile.id) { [weak self] result in
            guard
                let self = self,
                let appState = self.appState
            else { return print(NomiError.guardError("ChatController -> createChannel() -> createChannel()")) }

            switch result {
            case .failure(let error):
                if error == NomiError.channelAlreadyExists {
                    if let channel = appState.getChannel(forUserId: userProfile.id) {
                        self.errorMessage = ""
                        return self.openChannel(channelId: channel.id)
                    }
                }
                print(error.localizedDescription)
                self.errorMessage = NomiError.channelNotCreated.localizedDescription
            case .success(let channel):
                self.errorMessage = ""
                appState.add(channel: channel)
                self.openChannel(channelId: channel.id)
                self.dismiss()
            }
        }
    }
}

// MARK: CreateGroupChatView
extension ChatController {

    func openChannel(groupChannelId: String) {
        if let navigationManager = navigationManager {
            navigationManager.currentChannelId = groupChannelId
            navigationManager.currentChannelType = .groupChat
        }
    }

    func selectUser(userProfile: UserProfile) {
        if isSelected(userProfile: userProfile) {
            let index = selectedUsers.firstIndex(where: { $0.id == userProfile.id })!
            selectedUsers.remove(at: index)
        } else {
            selectedUsers.append(userProfile)
        }
    }

    func isSelected(userProfile: UserProfile) -> Bool {
        return selectedUsers.contains(where: { $0.id == userProfile.id })
    }

    func createGroupNextStep() {
        if selectedUsers.count < 1 {
            errorMessage = NomiError.createGroupNoUsers.localizedDescription
        } else {
            errorMessage = ""
            showGroupDetailView = true
        }
    }

    func createGroupChannel() {
        guard let firebaseController = firebaseController else { return }
        if groupDisplayName.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
            errorMessage = NomiError.createGroupNoName.localizedDescription
            return
        } else if groupDisplayName.count > 20 {
            errorMessage = NomiError.createGroupNameExceedsLimit.localizedDescription
            return
        } else {
            errorMessage = ""
        }

        firebaseController.createGroupChannel(
            displayName: groupDisplayName,
          description: groupDescription,
          avatar: selectedAvatar ?? "default_avatar",
          withUserIds: selectedUsers.map { $0.id }
        ) { [weak self] result in
            guard
                let self = self,
                let appState = self.appState
            else { return }

            switch result {
            case .failure(let error):
                print(error)
            case .success(let groupChannel):
                appState.add(groupChannel: groupChannel)
                self.openChannel(groupChannelId: groupChannel.id)
                self.dismiss()
            }
        }
    }

    func joinGroupChannel(_ groupChannel: GroupChannel) {
        guard
            let appState = appState,
            let userProfile = appState.userProfile,
            let firebaseController = firebaseController
        else {
            print(NomiError.guardError("ChatController -> joinGroupChannel()"))
            return errorMessage = NomiError.channelNotCreated.localizedDescription
        }

        firebaseController.sendChannelRequest(channelId: groupChannel.id,
                                              userId: userProfile.id,
                                              value: UserProfile.InvitePhase.requested)
    }
}

// MARK: GroupChatDetailView
extension ChatController {

    func addUsers(toGroupChannel: GroupChannel) {
        guard let firebaseController = firebaseController
        else { return print(NomiError.guardError("ChatController -> addUsers()")) }

        for user in selectedUsers {
            firebaseController.inviteRequest(forGroupChannel: toGroupChannel, userId: user.id)
        }
        dismiss()
    }

    func removeUserFromGroup(groupChannelId: String, userProfileId: String) {
        guard let firebaseController = firebaseController
        else { return print(NomiError.guardError("ChatController -> addUsers()")) }

        firebaseController.removeUser(fromGroupChannelId: groupChannelId, userId: userProfileId)

        dismiss()
    }
}
