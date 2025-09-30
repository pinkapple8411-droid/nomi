import SwiftUI
import OrderedCollections
import FirebaseDatabase
import Combine

struct PrivateChatView: View {
    @EnvironmentObject var chatController: ChatController
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var channelController: ChannelController
    @EnvironmentObject var firebaseController: FirebaseController
    @EnvironmentObject var userController: UserController
    @Environment(\.presentationMode) var presentationMode

    @StateObject private var timeService: TimeService = TimeService()
    @StateObject private var viewModel: ChatViewMessagesModel = ChatViewMessagesModel()

    @State private var isBlocked = false
    @State private var hasBlocked = false
    @State private var isAdminBlocked = false
    @State private var otherUserProfile: UserProfile?
    @State private var scrollToBottom: Bool = false

    let channelId: String

    @Environment(\.scenePhase) var scenePhase

    init(channelId: String) {
        self.channelId = channelId
    }

    var body: some View {
        PageWrapper(
            scrollToBottom: $scrollToBottom,
            toolbar: {
                let otherUserId = viewModel.channel?.users.first { $0 != userController.currentUser!.id}
                let otherUserName = appState.userName(forUserId: otherUserId ?? "")
                ToolBar(
                    title: otherUserName,
                    fontSize: Font.largeTitle,
                    style: .buttonTitleButton,
                    leftButton: {
                        Button {
                            self.presentationMode.wrappedValue.dismiss()
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .foregroundColor(.black)
                        }
                    },
                    rightButton: {
                        Button {
                            otherUserProfile = appState.userProfile(forUserId: otherUserId ?? "")
                        } label: {
                            Image(systemName: "info.circle")
                                .font(.title2)
                                .foregroundColor(.black)
                        }
                    })
                .accessibilityIdentifier(otherUserName)
            },
            content: {
                if let messages = appState.channels[channelId]?.messages, !messages.isEmpty {
                    MessagesView(messages: messages)
                } else {
                    Text(NSLocalizedString("no_messages_available", comment: ""))
                        .foregroundColor(.gray)
                }
            },
            textBar: {
                let otherUserId = viewModel.channel?.users.first { $0 != userController.currentUser!.id}
                let hasBlocked = appState.hasBlocked[otherUserId ?? ""] != nil
                let isBlocked = appState.isBlocked[otherUserId ?? ""] != nil
                if isAdminBlocked {
                    Text(NSLocalizedString("chat_view_admin_blocked", comment: ""))
                        .foregroundColor(Color.gray)
                        .padding(.bottom, 20)

                } else if hasBlocked || isBlocked {
                    let otherUserProfile = appState.userProfile(forUserId: otherUserId ?? "")
                    if isBlocked {
                        Text(String(format: NSLocalizedString("chat_view_blocked_by", comment: ""), otherUserProfile?.firstName ?? "een ander"))
                            .foregroundColor(Color.gray)
                            .padding(.bottom, 20)
                    } else {
                        Text(String(format: NSLocalizedString("chat_view_has_blocked", comment: ""), otherUserProfile?.firstName ?? "een ander"))
                            .foregroundColor(Color.gray)
                            .padding(.bottom, 20)
                    }
                } else {
                    ChatInput(
                        text: $chatController.message,
                        toChannelId: channelId
                    )
                }
            }
        )
        .navigationBarHidden(true)
        .onAppear {
            setupChat()

            Timer.scheduledTimer(withTimeInterval: 0.3, repeats: false) { _ in
                self.scrollToBottom = true
            }
        }
        .onChange(of: appState.channels[channelId]?.messages) { newMessages in
            guard let messages = newMessages,
                  let firstMessage = messages.first,
                  appState.isCurrentUser(forUserId: firstMessage.senderId)
            else {
                return
            }

            scrollToBottom = true
        }
        .onDisappear {
            chatController.removeKeyboardObserver()
            viewModel.reset()
            chatController.message = ""
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .inactive {
                self.presentationMode.wrappedValue.dismiss()
            }
        }
        .sheet(item: $otherUserProfile) { profile in
            FriendProfileView(
                firstname: profile.firstName,
                lastname: profile.lastName,
                age: "\(AppState.calculateAge(from: profile.birthdate) ?? 0)",
                city: profile.city,
                hobbies: profile.hobbies,
                bio: profile.bio,
                avatar: profile.avatar,
                userProfile: profile,
                selectedProfile: $otherUserProfile
            )
        }
    }

    private func setupUserBlockStatus() {
        if let chatUsers = appState.getChannel(forChannelId: channelId)?.users {
            for chatUser in chatUsers {
                if appState.hasBlocked[chatUser] != nil {
                    hasBlocked = true
                }
                if appState.isBlocked[chatUser] != nil {
                    isBlocked = true
                }
            }
        }
        if appState.isBlocked["-1"] != nil {
            isAdminBlocked = true
        }
    }

    private func setupChat() {
        NavigationManager.shared.currentChannelId = channelId
        NavigationManager.shared.currentChannelType = .privateChat
        chatController.addKeyboardObserver()
        viewModel.channel = appState.channels[channelId]
        viewModel.appState = appState
        viewModel.listenForMessages()

        setupUserBlockStatus()
    }
}
