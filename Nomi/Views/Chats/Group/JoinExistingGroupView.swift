import SwiftUI
import WrappingHStack

struct JoinExistingGroupChatView: View {
    var viewModel: ChatsViewModel
    @Binding var isShowingJoinGroupSheet: Bool
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController
    @EnvironmentObject var chatController: ChatController
    @Environment(\.presentationMode) private var presentationMode

    var body: some View {
        PageWrapper(
            toolbar: {
                ToolBar(
                    title: NSLocalizedString("participate_existing_group", comment: ""),
                    fontSize: Font.largeTitle,
                    style: .buttonTitleButton,
                    leftButton: {
                        Button {
                            isShowingJoinGroupSheet = false
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .foregroundColor(.black)
                        }
                    }
                )
                .padding(.top, 40)
            },
            content: {
                VStack {
                    ForEach(appState.groupChannelsInfo.values.filter { appState.checkIsParent(userId: appState.getGroupAdminId(groupChannelInfoId: $0.id) ?? "") }, id: \.id) { groupChannel in
                    // ForEach(appState.groupChannelsInfo.values, id: \.self.id) { groupChannel in
                        let isOwnGroup = appState.userProfile!.id == groupChannel.groupAdmin
                        let isInGroup = groupChannel.users.contains(appState.userProfile!.id)
                        if !isOwnGroup && !isInGroup {
                            Button {
                                chatController.groupAlertItem = groupChannel
                                chatController.showCreateChannelAlert.toggle()

                            } label: {
                                JoinGroupChatItem(groupChannel: groupChannel)
                            }
                        }
                    }.alert(isPresented: $chatController.showCreateChannelAlert) {
                        let string: String = chatController.groupAlertItem!.displayName
                        return Alert(title: Text(String(format: NSLocalizedString("create_groupchat_alert", comment: "Group aangevraagd voor %@"), string)),
                                     primaryButton: .default(Text(NSLocalizedString("create_chat_view_yes", comment: "")), action: {
                            chatController.joinGroupChannel(chatController.groupAlertItem!)
                            chatController.usersSelected = true
                            isShowingJoinGroupSheet = false

                        }), secondaryButton: .cancel(Text(NSLocalizedString("create_chat_view_no", comment: ""))))
                    }
                }
                .padding(.vertical, 20)
            }
        )
    }
}
