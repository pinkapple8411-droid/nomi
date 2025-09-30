import SwiftUI
import OrderedCollections
import FirebaseDatabase
import Combine

struct GroupChatView: View {
    @EnvironmentObject var chatController: ChatController
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var channelController: ChannelController
    @EnvironmentObject var firebaseController: FirebaseController
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var ChatsViewModel: ChatsViewModel

    @StateObject private var timeService: TimeService = TimeService()
    @StateObject private var viewModel: ChatViewMessagesModel = ChatViewMessagesModel()

    @State private var messageText: String = ""
    @State private var isAdminBlocked = false
    @State private var scrollToBottom: Bool = false
    @State private var isShowingDetailView = false
    @State var isInvited: Bool
    @State var showStartGoogleMeetAlert: Bool = false

    @Environment(\.scenePhase) private var scenePhase

    let groupChannelId: String

    init(groupChannelId: String, invited: Bool = false) {
        self.groupChannelId = groupChannelId
        isInvited = invited
    }

    func isCurrentUserAdmin() -> Bool {
        return channelController.userChannels.channels[groupChannelId]?.groupAdmin == FirebaseManager.shared.auth.currentUser?.uid
    }

    func openGoogleMeetSite() {
        if let url = URL(string: "https://meet.google.com/landing") {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }

    private func handleReply(message: Message) {
        chatsViewModel.setReplyTarget(message: message)
        chatController.addKeyboardObserver()
    }

    private func cancelReply() {
        chatsViewModel.clearReplyMode()
    }

    var body: some View {
        PageWrapper(
            scrollToBottom: $scrollToBottom,
            toolbar: {
                ToolBar(
                    title:
                        appState.groupChannels[groupChannelId]?.displayName ?? "",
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
                        // placeholder to get the name of the group in the middle
                        if isCurrentUserAdmin() {
                            Image(systemName: "chevron.left")
                                .foregroundColor(Color.clear)
                        }
                    },
                    rightButton: {
                        if isCurrentUserAdmin() {
                            Button {
                                showStartGoogleMeetAlert = true
                            } label: {
                                Image(systemName: "person.crop.square.badge.video")
                                    .font(.title2)
                                    .foregroundColor(.black)
                            }
                            .alert(isPresented: $showStartGoogleMeetAlert) {
                                Alert(
                                    title: Text(String(format: NSLocalizedString("question_start_google_meet_in_groupchat", comment: ""), appState.groupChannels[groupChannelId]?.displayName ?? "")),

                                    primaryButton: .default(Text(NSLocalizedString("yes", comment: ""))) {
                                        openGoogleMeetSite()
                                    },
                                    secondaryButton: .cancel(Text(NSLocalizedString("no", comment: "")))
                                )
                            }
                        }
                        Button {
                            self.isShowingDetailView = true
                        } label: {
                            Image(systemName: "info.circle")
                                .font(.title2)
                                .foregroundColor(.black)
                        }
                        .accessibilityIdentifier("showGroupInfoButton")
                    })

            },
            content: {
                if let messages = appState.groupChannels[groupChannelId]?.messages, !messages.isEmpty {
                    MessagesView(messages: messages, showName: true, onReply: handleReply)
                } else {
                    Text(NSLocalizedString("no_messages_available", comment: ""))
                        .foregroundColor(.gray)
                }
            },
            textBar: {
                if let repliedMessage = chatsViewModel.replyingToMessage {
                    ReplyPreview(message: repliedMessage, onCancel: cancelReply)
                }
                if isAdminBlocked {
                    Text(NSLocalizedString("chat_view_admin_blocked", comment: ""))
                        .foregroundColor(Color.gray)
                        .padding(.bottom, 20)

                } else if !isInvited {
                    ChatInput(
                        text: $chatController.message,
                        toChannelId: groupChannelId
                        repliedToMessageId: chatsViewModel.replyingToMessage?.id
                    )
                } else {
                    VStack {
                        Text(NSLocalizedString("group_invite_partake", comment: ""))
                        InviteBar(
                            approveAction: { chatController.acceptInvite(forGroupId: groupChannelId)
                                DispatchQueue.main.async {
                                    self.isInvited = false
                                    self.channelController.userChannels.channels[groupChannelId]?.invited = false
                                }
                                Timer.scheduledTimer(withTimeInterval: 0.2, repeats: false) { _ in
                                    chatController.addKeyboardObserver()
                                    viewModel.groupChannel = appState.groupChannels[groupChannelId]
                                    viewModel.appState = appState
                                    viewModel.listenForMessages()
                                    if appState.isBlocked["-1"] != nil {
                                        isAdminBlocked = true
                                    }
                                }
                            },
                            denyAction: { chatController.declineInvite(forGroupId: groupChannelId)
                                self.channelController.userChannels.channels[groupChannelId] = nil
                            },
                            content: {}
                        )
                    }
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
        .onChange(of: appState.groupChannels[groupChannelId]?.messages) { newMessages in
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
        .sheet(isPresented: self.$isShowingDetailView) {
            GroupChatDetailView(
                isAdmin:
                    appState.general == nil || groupChannelId == appState.general?.id
                    ? false
                : isCurrentUserAdmin(),
                groupChannelId: groupChannelId,
                isShowingDetailView: $isShowingDetailView,
                isInvited: isInvited,
                parentPresentationMode: presentationMode
            )
        }
    }

    private func setupChat() {
        NavigationManager.shared.currentChannelId = groupChannelId
        NavigationManager.shared.currentChannelType = .groupChat
        chatController.addKeyboardObserver()
        viewModel.groupChannel = appState.groupChannels[groupChannelId]
        viewModel.appState = appState
        viewModel.listenForMessages()

        if appState.isBlocked["-1"] != nil {
            isAdminBlocked = true
        }
    }
}

struct ReplyPreview: View {
    @EnvironmentObject var appState: AppState
    let message: Message
    var onCancel: () -> Void
    var body: some View {
        HStack(alignment: .top) {
            Rectangle()
            .fill(Color.blue)
            .frame(width: 4)

            VStack(alignment: .leading) {
                Text(appState.userName(forUserId: message.senderId))
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.blue)

                Text(message.message ?? (message.imageURL != nil ? "photo : file"))
                .font(.caption)
                .lineLimit(1)
                .truncationMode(.tail)
                .foregroundColor(.gray)
            }
            .padding(.vertical, 5)

            Spacer()
            Button(action: onCancel) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal)
        .background(Color(.systemGray6))
        .transition(.move(edge: .bottom))
    }
}