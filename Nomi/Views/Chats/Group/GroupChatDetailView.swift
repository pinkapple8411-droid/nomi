import SwiftUI
import FirebaseDatabase

struct CurrentGroup: Identifiable, Codable {
    let id, description, displayName, groupAdmin: String
    let createdAt: Int, avatar: String, users: [String]
    var requests: Set<String>
}

struct CurrentGroupUser: Codable {
    let firstName, lastName, color: String
}

final class GroupDetailViewModel: ObservableObject {
    @Published var errorMessage = ""
    @Published var group: CurrentGroup?

    private var dbRef = Database.database().reference()
    private var channelRequestRef = Database.database().reference().child("channel-requests")

    func listenToRealtimeDatabase(groupId: String) {
        guard FirebaseManager.shared.auth.currentUser?.uid != nil else {
            DispatchQueue.main.async {
                self.errorMessage = "Could not find firebase uid"
            }
            return
        }
        dbRef = (groupId == "general-channel" || groupId == "general-channel-parent") ? dbRef.child(groupId) : dbRef.child("group-channels").child(groupId)

        dbRef.observe(.value) { snapshot in
            guard let data = snapshot.value as? [String: Any] else {
                DispatchQueue.main.async {
                    self.errorMessage = "No data found"
                }
                return
            }
            let currentGroup = CurrentGroup(
                id: data["id"] as? String ?? "",
                description: data["description"] as? String ?? "",
                displayName: data["displayName"] as? String ?? "",
                groupAdmin: data["groupAdmin"] as? String ?? "",
                createdAt: data["createdAt"] as? Int ?? -1,
                avatar: data["avatar"] as? String ?? "",
                users: data["users"] as? [String] ?? [],
                requests: []
            )
            DispatchQueue.main.async {
                self.group = currentGroup
                self.fetchGroupRequests(groupId: groupId)
            }
        } withCancel: { error in
            DispatchQueue.main.async {
                self.errorMessage = "Failed to fetch group details"
            }
            print("Failed to fetch group details: \(groupId)", error)
        }
    }

    func fetchGroupRequests(groupId: String) {
        channelRequestRef.child(groupId).observe(.value) { snapshot in
            guard let data = snapshot.value as? [String: String] else {
                DispatchQueue.main.async {
                    self.errorMessage = "No Requests found"
                }
                return
            }
            DispatchQueue.main.async {
                data.forEach { key, value in
                    if value == "requested" { self.group?.requests.insert(key) }
                }
            }
        }
        channelRequestRef.child(groupId).observe(.childRemoved) { snapshot in
            DispatchQueue.main.async {
                self.group?.requests.remove(snapshot.key)
            }
        }
    }

    func stopListening() {
       dbRef.removeAllObservers()
       channelRequestRef.removeAllObservers()
   }
}

struct GroupChatDetailView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController
    @EnvironmentObject var chatController: ChatController
    @EnvironmentObject private var channelController: ChannelController
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var userController: UserController
    @Environment(\.presentationMode) var presentationMode
    var parentPresentationMode: Binding<PresentationMode>

    @StateObject private var viewModel = GroupDetailViewModel()
    @Binding var isShowingDetailView: Bool
    @State var isAddingUsers: Bool = false
    @State var isInvited: Bool

    @State private var selectedUser: UserProfile?
    @State private var selectedProfile: UserProfile?

    var isAdmin: Bool
    var groupChannelId: String
    @State var askForDeletionPermission: Bool = false
    @State private var selectedUsers: [UserProfile] = []

    @State private var requests: [String] = []

    init(isAdmin: Bool, groupChannelId: String, isShowingDetailView: Binding<Bool>, isInvited: Bool, parentPresentationMode: Binding<PresentationMode>) {
        self.isAdmin = isAdmin
        self.groupChannelId = groupChannelId
        self._isShowingDetailView = isShowingDetailView
        self.isInvited = isInvited
        self.parentPresentationMode = parentPresentationMode
    }

    private func toggleUserSelection(for userProfile: UserProfile) {
        if let index = selectedUsers.firstIndex(where: { $0.id == userProfile.id }) {
            selectedUsers.remove(at: index)
        } else {
            selectedUsers.append(userProfile)
        }
    }

    var body: some View {
        let chatChannel = channelController.userChannels.channels[groupChannelId]
        let convertedChannel: GroupChannel? = chatChannel.map { GroupChannel(chatChannel: $0) }

        if let channel: GroupChannel? = (appState.general == nil || appState.general?.id == groupChannelId)
            ? appState.general
            : convertedChannel {
            PageWrapper(
                toolbar: {
                    ToolBar(
                        title: channel!.displayName,
                        fontSize: Font.largeTitle,
                        style: .buttonTitleButton,
                        leftButton: {
                            Button(action: {
                                isShowingDetailView = false
                            }) {
                                Image(systemName: "chevron.left")
                                    .font(.title2)
                                    .foregroundColor(.black)
                            }
                        }
                    )
                    .padding(.top, 30)
                    .padding(.bottom, 10)
                },
                content: {
                    VStack(spacing: 10) {
                        VStack {
                            if isAdmin {
                                GroupPhotoPicker(
                                    actionSheetTitle: NSLocalizedString("photo_picker_actionsheet_title_profile_picture", comment: ""),
                                    imagePickPhotoDelegate: FirebaseUploadGroupProfileImage(),
                                    imagePickAvatarDelegate: FirebaseUploadDefaultGroupImage(),
                                    id: groupChannelId,
                                    imageUrl: viewModel.group?.avatar
                                )
                            } else {
                                CustomImage(imageResource: channel!.avatar)
                                    .frame(width: 96, height: 96)
                                    .scaledToFit()
                                    .clipShape(Circle())
                            }
                            VStack {
                                Text("\(NSLocalizedString("groupchat_detail_created_at_prefix", comment: "")) \(Date.toStringDate(channel!.createdAt))")
                                    .foregroundColor(.gray)
                                Text(channel!.description)
                            }
                            .padding(.vertical, 10)

                            if isAdmin {
                                Button {
                                    isAddingUsers = true
                                } label: {
                                    HStack {
                                        Image(systemName: "plus.circle.fill")
                                        Text(NSLocalizedString("groupchat_detail_add_members", comment: ""))
                                        Spacer()
                                    }
                                    .padding(.horizontal, 10)
                                }
                                .frame(height: 50)
                                .foregroundColor(Color("peacockBlue"))
                                .background(Color("nomi_appbar"))
                                .cornerRadius(8)
                            }
                        }
                        .frame(maxWidth: .infinity)

                        ScrollView {
                            GroupBox {
                                let userCount = 1 + (viewModel.group?.users.filter { appState.checkIsParent(userId: $0) }.count ?? 0)

                                Text(String(format: NSLocalizedString("members_in_chat", comment: ""), userCount, userCount == 1 ? "" : "s"))
                                    .font(.largeTitle)
                                    .padding(.bottom, 10)
                                VStack {
                                    if !isInvited {
                                        let currentUser = userController.currentUser ?? nil
                                        if currentUser != nil {
                                            LargeUserItem(userProfile: currentUser!)
                                        }
                                    }
                                    ForEach(viewModel.group?.users ?? [], id: \.self) { userId in
                                        if let userProfile = appState.userProfile(forUserId: userId),
                                           appState.checkIsParent(userId: userId) {
                                            Button {
                                                selectedUser = userProfile
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                                    selectedProfile = userProfile
                                                }
                                            } label: {
                                                LargeUserItem(
                                                    userProfile: userProfile,
                                                    button: {
                                                        Image(systemName: "arrow.right")
                                                    }
                                                )
                                                .padding(.bottom, 10)
                                            }
                                        }
                                    }
                                }
                            }
                            .groupBoxStyle(GroupBoxSavedStyle())
                            VStack {
                                Spacer()
                                if appState.general != nil && appState.general?.id != groupChannelId &&
                                    !isInvited {
                                    Button {
                                        askForDeletionPermission = true
                                    } label: {
                                        HStack {
                                            Image(systemName: "rectangle.portrait.and.arrow.forward")
                                                .font(.system(size: 20, weight: .bold))
                                            Text(NSLocalizedString("groupchat_detail_leave", comment: ""))
                                            Spacer()
                                        }
                                        .padding(.horizontal, 10)
                                    }
                                    .accessibilityIdentifier("leaveGroupchatButton")
                                    .frame(height: 50)
                                    .foregroundColor(Color("nomi_error"))
                                    .background(Color("nomi_appbar"))
                                    .cornerRadius(8)
                                    .alert(isPresented: $askForDeletionPermission) {
                                        return Alert(
                                            title: Text(String(format: NSLocalizedString("groupchat_detail_leave_confirmation", comment: ""), channel!.displayName)),
                                            message: Text(""),
                                            primaryButton: .destructive(Text(NSLocalizedString("groupchat_detail_leave", comment: ""))) {
                                                chatController.removeUserFromGroup(groupChannelId: groupChannelId, userProfileId: userController.currentUser!.id)
                                                navigationManager.currentChannelId = nil
                                                navigationManager.currentMainView = .chats
                                                navigationManager.currentChannelType = nil
                                                isShowingDetailView = false
                                                parentPresentationMode.wrappedValue.dismiss()
                                            },
                                            secondaryButton: .cancel()
                                        )
                                    }
                                }
                                if isAdmin {
                                    GroupRequestsView(
                                        requests: $requests,
                                        groupChannelId: groupChannelId
                                    )
                                }
                            }
                        }
                        .sheet(item: $selectedProfile) { profile in
                            FriendProfileView(
                                firstname: profile.firstName,
                                lastname: profile.lastName,
                                age: "\(AppState.calculateAge(from: profile.birthdate) ?? 0)",
                                city: profile.city,
                                hobbies: profile.hobbies,
                                bio: profile.bio,
                                avatar: profile.avatar,
                                userProfile: profile,
                                selectedProfile: $selectedProfile
                            )
                        }

                        Spacer()
                    }
                    .navigationViewStyle(.stack)
                    .navigationBarTitle("", displayMode: .inline)
                    .onAppear { viewModel.listenToRealtimeDatabase(groupId: groupChannelId) }
                    .onDisappear { viewModel.stopListening() }
                    .sheet(isPresented: $isAddingUsers) {
                        selectUsersView(isPresented: $isAddingUsers)
                    }
                }
            )
        }
    }

    private func selectUsersView(isPresented: Binding<Bool>) -> some View {
        return PageWrapper(
            toolbar: {
                ToolBar(
                    title: NSLocalizedString("groupchat_detail_add_members", comment: ""),
                    fontSize: Font.largeTitle,
                    style: .buttonTitleButton,
                    leftButton: {
                        Button {
                            isPresented.wrappedValue = false
                        } label: {
                            Image(systemName: "chevron.left")
                                .foregroundColor(.primary)
                        }
                    },
                    rightButton: {
                        if chatController.selectedUsers.count > 0 {
                            Button {
                                if let groupChannel = appState.groupChannels[groupChannelId] {
                                    chatController.selectedUsers = selectedUsers
                                    chatController.addUsers(toGroupChannel: groupChannel)
                                    isPresented.wrappedValue = false
                                }
                            } label: {
                                Text(NSLocalizedString("next", comment: ""))
                                    .foregroundColor(Color("peacockBlue"))
                            }
                        } else {
                            Text(NSLocalizedString("next", comment: ""))
                                .foregroundColor(Color.gray)
                        }
                    }
                )
                .padding(.top, 30)
            },
            content: {
                VStack {
                    Text(chatController.errorMessage)
                        .foregroundColor(.red)

                    ScrollView {
                        ForEach(appState.userProfiles.values.filter { !$0.isInvisibleUser
                            && appState.checkIsParent(userId: $0.id) }.sorted(by: { $0.id < $1.id }), id: \.id) { userProfile in
                            let hasBlocked = appState.hasBlocked[userProfile.id] != nil
                            let isBlocked = appState.isBlocked[userProfile.id] != nil
                            if (!hasBlocked && !isBlocked)
                                && viewModel.group?.users.contains(userProfile.id) == false {
                                Button { toggleUserSelection(for: userProfile) } label: {
                                    LargeUserItem(
                                        userProfile: userProfile,
                                        button: {
                                            Button {
                                                chatController.selectUser(userProfile: userProfile)
                                                selectedUsers.append(userProfile)
                                            } label: {
                                                if chatController.isSelected(userProfile: userProfile) {
                                                    Image(systemName: "checkmark.circle.fill")
                                                        .foregroundColor(Color("peacockBlue"))
                                                        .font(.title)
                                                } else {
                                                    Image(systemName: "circle")
                                                        .foregroundColor(Color("peacockBlue"))
                                                        .font(.title)
                                                }
                                            }
                                            .buttonStyle(PlainButtonStyle())
                                            .animation(.easeIn(duration: 0.2))
                                        }
                                    )
                                    .animation(.easeIn(duration: 0.5))
                                }
                            }
                        }
                    }
                }
            }
        )
    }
}

struct GroupBoxSavedStyle: GroupBoxStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            configuration.label
            configuration.content
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color("nomi_appbar")))
    }
}

struct GroupRequestsView: View {
    @Binding var requests: [String]
    @State var finishedRequests: [String] = []
    var groupChannelId: String
    @EnvironmentObject private var channelController: ChannelController
    @EnvironmentObject private var appState: AppState

    var body: some View {
            VStack(alignment: .leading) {
                Text((requests.isEmpty || requests.sorted() == finishedRequests.sorted()) ? "" : NSLocalizedString("groupchat_detail_nav_invites", comment: ""))
                    .font(.largeTitle)
                if !requests.isEmpty {
                ForEach($requests, id: \.self) { requestUserId in
                    if !finishedRequests.contains(requestUserId.wrappedValue) {
                        VStack {
                            if let userProfile = appState.userProfile(forUserId: requestUserId.wrappedValue) {
                                LargeUserItem(userProfile: userProfile)
                            }

                            HStack {
                                CustomButton(
                                    NSLocalizedString("group_invite_decline", comment: ""),
                                    action: {
                                        channelController.denyChannelRequest(channelId: groupChannelId, userId: requestUserId.wrappedValue) { success, errorMessage in
                                            if success {
                                                finishedRequests.append(requestUserId.wrappedValue)
                                            } else {
                                                print("Error denying request: \(errorMessage ?? "")")
                                            }
                                        }
                                    },
                                    image: Image(systemName: "x.circle.fill"),
                                    color: Color("nomi_error")
                                )

                                CustomButton(
                                    NSLocalizedString("group_invite_accept", comment: ""),
                                    action: {
                                        channelController.acceptChannelRequest(channelId: groupChannelId, userId: requestUserId.wrappedValue) { success, errorMessage in
                                            if success {
                                                finishedRequests.append(requestUserId.wrappedValue)
                                            } else {
                                                print("Error accepting request: \(errorMessage ?? "")")
                                            }
                                        }
                                    },
                                    image: Image(systemName: "checkmark.circle.fill"),
                                    color: Color("nomi_button")
                                )
                            }
                            .padding(10)
                        }
                    }
                }
            }
        }
        .onAppear {
            channelController.fetchChannelRequests(channelId: groupChannelId) { fetchedRequests in
                requests = fetchedRequests ?? []
            }
        }
    }
}
