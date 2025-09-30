import SwiftUI
import Combine
import Firebase

struct ChannelLinkView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var channelController: ChannelController
    @EnvironmentObject var chatController: ChatController
    @EnvironmentObject var firebaseController: FirebaseController
    @EnvironmentObject var onboardingController: OnboardingController
    @EnvironmentObject var notificationManager: NotificationManager
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var profileController: ProfileController

    var channelId: String
    var isGroup: Bool
    var isInvited: Bool

    @State var channel: Channel?
    @State var groupChannel: GroupChannel?

    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        HStack {
            NavigationLink {
                if isGroup && groupChannel != nil {
                    GroupChatView(groupChannelId: groupChannel!.id, invited: isInvited)
                } else if isGroup == false && channel != nil {
                    PrivateChatView(channelId: channel!.id)
                }
            } label: {
                if isGroup && groupChannel != nil {
                    GroupChatItem(channel: groupChannel!, isInvited: isInvited)
                } else if isGroup == false && channel != nil {
                    PrivateChatItem(channel: channel!)
                }
            }
        }
        .onAppear {
            updateData()
        }
        .onChange(of: channelController.userChannels.channels) { _ in
            updateData()
        }
        .onChange(of: channelController.lastMessageActivityTimestamp) { _ in
            updateData()
        }
        .onChange(of: appState.channels) { _ in
            print("Refreshing channels")
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                updateData()
            }
        }
    }

    func updateData() {
        if isGroup {
            groupChannel = appState.groupChannels[channelId]
        } else {
            channel = appState.channels[channelId]
        }
    }
}
