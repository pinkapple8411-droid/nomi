import Foundation
import SwiftUI

struct MessagesView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var timeService: TimeService = TimeService()
    var messages: [Message]
    var showName: Bool? = false
    var onReply: [Message]
    var uniqueMessages: [Message] {
            var seen = Set<String>()
            return messages.filter { message in
                guard !seen.contains(message.id) else { return false }
                seen.insert(message.id)
                return true
            }
        }

    @State private var hasPerformedInitialScroll = false

    var body: some View {
        Group {
            if uniqueMessages.isEmpty {
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text(NSLocalizedString("chat_loading", comment: ""))
                            .font(.defaultText)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityIdentifier("loadingMessages")
            } else {
                ScrollViewReader { scrollViewProxy in
                    ScrollView {
                        LazyVStack(spacing: 20) {
                            ForEach(uniqueMessages.reversed(), id: \.id) { message in
                                let isCurrentUser = appState.isCurrentUser(forUserId: message.senderId)
                                if message.showDate {
                                    ChatDateDivider(timesnewroman: timeService.unixTimestampToDateString(startTime: String(message.timestamp), asDateFormat: false))
                                        .padding(.top, 25)
                                    // .id("DateDivider_\(message.timestamp)")
                                }

                                ChatBubble(
                                    message: message,
                                    isCurrentUser: isCurrentUser,
                                    showName: showName ?? false
                                    onReply: {messageToReply in
                                        onReply(messageToReply)}
                                )
                                // .id(message.id)
                            }
                            .accessibilityIdentifier("messages")
                        }
                        .padding(.vertical)
                    }
                    .onAppear {
                        if let newestMessageId = uniqueMessages.first?.id {
                            DispatchQueue.main.async {
                                scrollViewProxy.scrollTo(newestMessageId, anchor: .bottom)
                                hasPerformedInitialScroll = true
                            }
                        } else {
                            hasPerformedInitialScroll = false
                        }
                    }
                    .onChange(of: uniqueMessages) { currentMessages in
                        guard let newestMessageId = currentMessages.first?.id else {
                            if currentMessages.isEmpty {
                                hasPerformedInitialScroll = false
                            }
                            return
                        }

                        if !hasPerformedInitialScroll {
                            DispatchQueue.main.async {
                                scrollViewProxy.scrollTo(newestMessageId, anchor: .bottom)
                                hasPerformedInitialScroll = true
                            }
                        } else {
                            DispatchQueue.main.async {
                                withAnimation {
                                    scrollViewProxy.scrollTo(newestMessageId, anchor: .bottom)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
