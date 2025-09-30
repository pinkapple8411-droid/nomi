import SwiftUI
import OrderedCollections
import FirebaseDatabase

struct ChatsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var channelController: ChannelController
    @EnvironmentObject var chatController: ChatController
    @EnvironmentObject var firebaseController: FirebaseController
    @EnvironmentObject var onboardingController: OnboardingController
    @EnvironmentObject var notificationManager: NotificationManager
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var profileController: ProfileController

    @StateObject var viewModel: ChatsViewModel = ChatsViewModel()
    @Environment(\.scenePhase) private var scenePhase

    private var sortedChannels: [ChatChannel] {
        return Array(channelController.userChannels.channels.values)
            .filter { $0.id != "general-channel" && $0.id != "general-channel-parent" }
            .sorted {
                let invitedComparison = $0.invited && !$1.invited
                if invitedComparison { return true }
                if !$0.invited && $1.invited { return false }

                return ($0.messages.values.last?.timestamp ?? $0.createdAt) >
                       ($1.messages.values.last?.timestamp ?? $1.createdAt)
            }
    }

    private var invitedChannels: [ChatChannel] {
        return sortedChannels.filter { $0.invited }
    }

    private var nonInvitedChannels: [ChatChannel] {
        return sortedChannels.filter { !$0.invited }
    }

    var body: some View {
        NavigationView {
            PageWrapper(
                toolbar: {
                    ToolBar(
                        title: NSLocalizedString("tab_chats", comment: ""),
                        imageName: "joy_en_josie_kijken",
                        style: .titleIconButton,
                        rightButton: {
                            if let userProfile = appState.userProfile, userProfile.canPrivateChat {
                                Button { viewModel.creatingChat = true } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .resizable()
                                        .foregroundColor(Color("peacockBlue"))
                                }
                                .frame(width: 24, height: 24)
                                .accessibilityIdentifier("makeNewChatButton")
                            }
                        }
                    )
                },
                content: {
                    navigationManager.currentMessageView()
                   if let general = appState.general {
                        NavigationLink(destination: GroupChatView(groupChannelId: general.id)) {
                            GroupChatItem(channel: general)
                        }
                        .accessibilityIdentifier("generalChannel")
                    }

                    if let userProfile = appState.userProfile {
                        Text(chatController.errorMessage)
                            .foregroundColor(.red)
                            .padding(.leading, 10)

                        Divider()

                        VStack(spacing: 20) {
                            if !invitedChannels.filter({appState.checkIsParent(userId: $0.groupAdmin)}).isEmpty {
                                VStack(alignment: .leading) {
                                    Text(NSLocalizedString("is_invited", comment: ""))
                                        .font(.largeTitle)

                                    ForEach(invitedChannels.filter { appState.checkIsParent(userId: $0.groupAdmin)}, id: \.self.id) { channel in
                                        ChannelLinkView(
                                            channelId: channel.id,
                                            isGroup: channel.isGroup,
                                            isInvited: channel.invited
                                        )
                                    }

                                    Divider()
                                        .padding(.top, 10)
                                }
                                .padding(.vertical, 20)
                            }

                            ForEach(nonInvitedChannels, id: \.self.id) { channel in
                                ChannelLinkView(
                                    channelId: channel.id,
                                    isGroup: channel.isGroup,
                                    isInvited: channel.invited
                                )
                            }

                            if !userProfile.canPrivateChat {
                                VStack(alignment: .leading, spacing: 5) {
                                    Spacer()
                                    Text(NSLocalizedString(
                                        userProfile.isInvisibleUser ? "chats_is_invisible_user" : "chats_overview_private_not_allowed",
                                        comment: "No access to private chats"
                                    ))
                                    .frame(maxWidth: 360, maxHeight: 300, alignment: .leading)
                                }
                            }
                        }
                    }
                }
            )
            .navigationViewStyle(.stack)
        }
        .sheet(isPresented: $viewModel.creatingChat) {
            CreateChatView(viewModel: viewModel)
        }
        .onAppear {
            channelController.fetchUserChannels()
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                channelController.fetchUserChannels()
            }
        }
    }
}
