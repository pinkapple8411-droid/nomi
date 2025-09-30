import SwiftUI

struct GroupChatItem: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController
    @EnvironmentObject var channelController: ChannelController
    @ObservedObject var channel: GroupChannel

    @Environment(\.scenePhase) private var scenePhase
    @State private var refreshID = UUID()

    var isInvited: Bool? = false
    var isLoading: Bool = false
    var largeItem: Bool? = false

    var body: some View {
        Group {
            if largeItem == nil || largeItem == false {
                CustomImage(imageResource: channel.avatar)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 64, height: 64)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(channel.displayName)
                        .fontWeight(.semibold)
                        .foregroundColor(.black)

                    HStack {
                        if isInvited == true {
                            Text(NSLocalizedString("group_invite_text", comment: ""))
                                .foregroundColor(Color("peacockBlue"))
                                .underline(true)
                        } else {
                            let lastMsg = channel.messages.first
                            let lastMsgSenderId = lastMsg?.senderId ?? ""
                            let lastMsgText = lastMsg?.message ?? ""
                            let lastMsgHasImage = lastMsg?.imageURL != nil
                            let senderProfile = appState.userProfile(forUserId: lastMsgSenderId)
                            let isCurrentUserSender = appState.isCurrentUser(forUserId: lastMsgSenderId)

                            if isCurrentUserSender {
                                Text("Jij: \(lastMsgHasImage ? "📷" : lastMsgText)")
                                    .lineLimit(1)
                                    .truncationMode(.tail)
                            } else if !lastMsgSenderId.isEmpty {
                                Text("\(senderProfile?.firstName ?? "...") : \(lastMsgHasImage ? "📷" : lastMsgText)")
                                    .lineLimit(1)
                                    .truncationMode(.tail)
                            }
                        }
                        Spacer()
                    }
                    .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack {
                    Text(Date.toChannelOverviewDateTimeFormat(appState.latestMessageSendTimestamp(forGroupChannel: channel)))
                        .foregroundColor(.gray)
                }
            } else {
                MessagesView(messages: channel.messages, showName: true)
            }
        }
        .frame(height: (largeItem == true) ? 300 : 64)
        .id(refreshID)
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                refreshID = UUID()
            }
        }
    }
}
