import SwiftUI

struct PrivateChatItem: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController
    @EnvironmentObject var channelController: ChannelController
    @ObservedObject var channel: Channel

    @Environment(\.scenePhase) private var scenePhase
    @State private var refreshID = UUID()

    var body: some View {
        HStack(alignment: .center) {
            CustomImage(imageResource: appState.avatar(forChannel: channel))
                .aspectRatio(contentMode: .fit)
                .frame(width: 64, height: 64)
                .clipShape(Circle())

            VStack(alignment: .leading) {
                Text(appState.displayName(forChannel: channel))
                    .fontWeight(.semibold)
                    .foregroundColor(.black)

                HStack {
                    let lastMsg = channel.messages.first
                    let lastMsgSenderId = lastMsg?.senderId ?? ""
                    let lastMsgText = lastMsg?.message ?? ""
                    let lastMsgHasImage = lastMsg?.imageURL != nil
                    let isCurrentUserSender = appState.isCurrentUser(forUserId: lastMsgSenderId)

                    if isCurrentUserSender {
                        Text(String(format: NSLocalizedString("preview_message_current_user", comment: ""), lastMsgHasImage ? "📷" : lastMsgText))
                            .lineLimit(1)
                            .truncationMode(.tail)
                    } else if !lastMsgSenderId.isEmpty {
                        Text("\(lastMsgHasImage ? "📷" : lastMsgText)")
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundColor(Color.gray)
            }
            Spacer()

            VStack {
                Text(Date.toChannelOverviewDateTimeFormat(appState.latestMessageSendTimestamp(forChannel: channel)))
                    .foregroundColor(Color.gray)
                Spacer()
            }
        }
        .frame(height: 64)
        .id(refreshID)
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                refreshID = UUID()
            }
        }
    }
}
