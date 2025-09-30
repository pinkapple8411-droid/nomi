// import SwiftUI
// import OrderedCollections
// import FirebaseDatabase
// import Combine
//
// final class GroupChatViewMessagesModel: ObservableObject {
//    @Published var toggleRefresh = false
//
//    var currentItemTopId: String?
//    var currentItemBottomId: String?
//    var groupChannel: GroupChannel?
//    var cancellable: AnyCancellable?
//    var itemCount = 0
//    var appState: AppState?
//
//    func listenForMessages() {
//        guard groupChannel != nil else {return}
//        guard groupChannel!.messages.count > 0 else {return}
//
//        self.cancellable = self.groupChannel!.$messages
//        .sink { _ in
//            DispatchQueue.main.async {
//                self.toggleRefresh = !self.toggleRefresh
//            }
//        }
//    }
//
//    func getRequiredScrollPositionId() -> String {
//        guard groupChannel != nil else {return ""}
//        guard groupChannel!.messages.count > 0 else {return ""}
//        guard appState != nil else {return ""}
//
//        var toBeReturned = ""
//
//        if currentItemTopId == nil || groupChannel!.messages.count - itemCount == 0 {
//            currentItemTopId = groupChannel!.messages.last!.id
//            currentItemBottomId = groupChannel!.messages.first!.id
//            itemCount = groupChannel!.messages.count
//            return groupChannel!.messages.first!.id
//        }
//        if currentItemTopId != groupChannel!.messages.last!.id {
//            toBeReturned = currentItemTopId!
//        }
//        if currentItemBottomId != groupChannel!.messages.first!.id {
//            currentItemBottomId = groupChannel!.messages.first!.id
//            itemCount = groupChannel!.messages.count
//            if appState!.isCurrentUser(forUserId: groupChannel!.messages.first!.senderId) {
//                return groupChannel!.messages.first!.id
//            }
//        }
//        currentItemTopId = groupChannel!.messages.last!.id
//        itemCount = groupChannel!.messages.count
//        return toBeReturned
//    }
//
//    func reset() {
//        currentItemTopId = nil
//        currentItemBottomId = nil
//        itemCount = 0
//    }
// }
//
// struct GroupChatView: View {
//    @ObservedObject var channelController: ChannelController = ChannelController.shared
//    @StateObject private var viewModel: GroupChatViewMessagesModel = GroupChatViewMessagesModel()
//
//    @EnvironmentObject var chatController: ChatController
//    @EnvironmentObject var navigationManager: NavigationManager
//    @EnvironmentObject var appState: AppState
//
//    @State private var isAdminBlocked = false
//    @State var isLoading = true
//
//    let groupChannelId: String
//
//    func unixTimestampTodateString(startTime: String) -> String {
//        let epocStart = TimeInterval(startTime)
//        let convertedStart = Date(timeIntervalSince1970: epocStart!)
//        let dataformatteur = DateFormatter()
//        dataformatteur.dateFormat = "EEEE dd MMM"
//        dataformatteur.locale = NSLocale.current
//        let str_date = dataformatteur.string(from: convertedStart)
//        return str_date
//    }
//
//    @State private var isShowingDetailView = false
//    @State var isInvited: Bool
//
//    init(groupChannelId: String, invited: Bool = false) {
//        self.groupChannelId = groupChannelId
//        isInvited = invited
//    }
//
//    var body: some View {
//        Background {
//            VStack(spacing: 0) {
//                NavigationLink<EmptyView, GroupChatDetailView>(
//                    isActive: $isShowingDetailView,
//                    destination: {
//                        GroupChatDetailView(
//                            isAdmin: channelController.userChannels.channels[groupChannelId]?.groupAdmin == FirebaseManager.shared.auth.currentUser?.uid,
//                            groupChannelId: groupChannelId
//                        )
//                    },
//                    label: {
//                        EmptyView()
//                    }
//                )
//                Divider()
//                if appState.groupChannels[groupChannelId] != nil {
//                    ScrollView {
//                        GeometryReader { proxy in
//                            let offset = proxy.frame(in: .named("scroll")).minY
//                            Color.clear.preference(key: ScrollViewOffsetPreferenceKey.self, value: offset)
//                        }
//                        ScrollViewReader { scrollViewProxy in
//                            LazyVStack(spacing: 0) {
//                                ForEach(appState.groupChannels[groupChannelId]!.messages.reversed(), id: \.self.id) { message in
//                                    let isCurrentUser = self.appState.isCurrentUser(forUserId: message.senderId)
//                                    if message.showDate == true {
//                                        ChatDateDivider(timesnewroman: unixTimestampTodateString(startTime: String(message.timestamp)))
//                                            .padding(3)
//                                            .id("DateDivider_\(message.timestamp)")
//                                    }
//                                    ChatBubble(message: message,
//                                               isCurrentUser: isCurrentUser, showName: !isCurrentUser)
//                                    .id(message.id)
//                                }
//                            }
//                            .onAppear {
//                                if appState.groupChannels[groupChannelId]!.messages.count > 0 {
//                                    let id = viewModel.getRequiredScrollPositionId()
//                                    if id != "" {
//                                        chatController.scrollToBottom(scrollView: scrollViewProxy,
//                                                                      toId: id ?? "Unkown",
//                                                                      scrollWithAnimation: false)
//                                    }
//                                }
//                            }
//                        }.id(UUID().uuidString)
//                    }
//                    .coordinateSpace(name: "scroll")
//                    .onPreferenceChange(ScrollViewOffsetPreferenceKey.self) { value in
//                        if value == 0 && appState.groupChannels[groupChannelId]!.messages.count != 0 && !self.isLoading {
//                            appState.groupChannels[groupChannelId]!.decryptOldMessages()
//                        }
//                    }
//                }
//                Spacer()
//                HStack {
//                    if !isAdminBlocked {
//                        if !isInvited {
//                            NomiTextEditor(text: $chatController.message)
//                        }
//                        Button(action: {
//                            chatController.sendMessage(toChannelId: groupChannelId)
//                        }) {
//                            Image(systemName: "paperplane.fill")
//                                .resizable()
//                                .aspectRatio(contentMode: .fit)
//                                .frame(width: 38, height: 38)
//                                .foregroundColor(Color.gray)
//                                .padding(10)
//                                .background(Color.white)
//                        }
//                        .padding(.trailing, 10)
//                        .disabled(chatController.message.isEmpty)
//                    }
//                }
//                .padding(.horizontal, 10)
//                .padding(.bottom, 10)
//                if isInvited {
//                    VStack {
//                        Divider()
//                        Text(NSLocalizedString("group_invite_partake", comment: ""))
//                            .font(.defaultText)
//                        ApproveDenyOverlay(
//                            approveAction: { chatController.acceptInvite(forGroupId: groupChannelId)
//                                DispatchQueue.main.async {
//                                    self.isInvited = false
//                                    self.isLoading = true
//                                    self.channelController.userChannels.channels[groupChannelId]?.invited = false
//                                }
//                                Timer.scheduledTimer(withTimeInterval: 0.2, repeats: false) { _ in
//                                    chatController.addKeyboardObserver()
//                                    viewModel.groupChannel = appState.groupChannels[groupChannelId]
//                                    viewModel.appState = appState
//                                    viewModel.listenForMessages()
//                                    if appState.isBlocked["-1"] != nil {
//                                        isAdminBlocked = true
//                                    }
//                                }
//                            },
//                            denyAction: { chatController.declineInvite(forGroupId: groupChannelId)
//                                self.channelController.userChannels.channels[groupChannelId] = nil
//                            }
//                        ) {}
//                    }
//                }
//            }
//            .environmentObject(self.appState)
//        }
//        .navigationViewStyle(.stack)
//        .navigationBarTitleDisplayMode(.inline)
//        .toolbar {
//            ToolbarItem(placement: .principal) {
//                if let displayName = channelController.userChannels.channels[groupChannelId]?.displayName {
//                    Button(displayName) {
//                        self.isShowingDetailView = true
//                    }
//                }
//            }
//        }
//        .onAppear {
//            print("Current channel: \(groupChannelId)")
//            NavigationManager.shared.currentChannelId = groupChannelId
//            NavigationManager.shared.currentChannelType = .groupChat
//            chatController.addKeyboardObserver()
//            viewModel.groupChannel = appState.groupChannels[groupChannelId]
//            viewModel.appState = appState
//            viewModel.listenForMessages()
//            if appState.isBlocked["-1"] != nil {
//                isAdminBlocked = true
//            }
//
//            Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { _ in
//                self.isLoading = false
//            }
//        }
//        .onDisappear {
//            chatController.removeKeyboardObserver()
//            viewModel.reset()
//        }
//    }
// }
//
// struct ScrollViewOffsetPreferenceKey: PreferenceKey {
//    static var defaultValue: CGFloat = .zero
//
//    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
//    }
// }
