import Foundation
import SwiftUI

class NavigationManager: ObservableObject {

    var appState: AppState?
    static let shared = NavigationManager()

    @Published var shouldRefreshChat: Bool = false
    @Published var currentMainView: Tabs = .home
    @Published var currentChannelId: String?
    @Published var currentChannelType: ChannelType?
}

// MARK: MainView
extension NavigationManager {

    func navigate(mainView: Tabs) {
        currentMainView = mainView
    }

    @ViewBuilder
    func currentMessageView() -> some View {
        if let currentChannelId = currentChannelId {
            let currentChannelActive = Binding<Bool>(get: {
                var active = currentChannelId.isEmpty
                active.toggle()
                return active

            }, set: { _ in
                self.currentChannelId = nil
                self.currentChannelType = nil
            })

            NavigationLink(isActive: currentChannelActive,
                           destination: { messageDestination() },
                           label: { EmptyView() })
            .hidden()
        }
    }

    @ViewBuilder
    private func messageDestination() -> some View {
        if let appState = appState,
           let currentChannelId = currentChannelId,
           let currentChannelType = currentChannelType {

            if currentChannelId != "" {
                switch currentChannelType {
                case .privateChat:
                    PrivateChatView(channelId: currentChannelId)
                case .groupChat:
                    GroupChatView(groupChannelId: currentChannelId )
                case .generalChat:
                    GroupChatView(groupChannelId: currentChannelId )
                }
            }
        }
    }
}
