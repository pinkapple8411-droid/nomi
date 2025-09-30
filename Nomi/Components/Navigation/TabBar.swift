import SwiftUI

struct TabBarItem {
    let iconActive: String
    let iconInactive: String
    let name: String
}

struct TabBar: View {

    @EnvironmentObject var navigationManager: NavigationManager
    @Binding var selectedTab: Tabs
    @State private var keyboardObserver: NSObjectProtocol?
    @Binding var refreshId: UUID

    let tabDict: [Tabs: TabBarItem] = [
        .home: TabBarItem(iconActive: "house.fill", iconInactive: "house", name: "tab_home"),
        .chats: TabBarItem(iconActive: "bubble.left.and.text.bubble.right.fill", iconInactive: "bubble.left.and.text.bubble.right", name: "tab_chats"),
        .community: TabBarItem(iconActive: "person.3.fill", iconInactive: "person.3", name: "tab_facebook_feature"),
        .events: TabBarItem(iconActive: "calendar", iconInactive: "calendar", name: "tab_events"),
        .info: TabBarItem(iconActive: "info.circle.fill", iconInactive: "info.circle", name: "tab_info")
    ]

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            ForEach(Tabs.allCases, id: \.self) { tab in
                if let tabItem = tabDict[tab] {
                    Button {
                        if selectedTab == tab {
                            refreshId = UUID()
                        }
                        selectedTab = tab
                        navigationManager.currentMainView = tab
                        navigationManager.currentChannelId = nil
                        navigationManager.currentChannelType = nil
                    } label: {
                        TabBarButton(tabItem: tabItem, isActive: selectedTab == tab)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier(tabItem.name)
                }
           }
        }
        .frame(height: 85)
        .background(Color("nomi_appbar"))
    }
}
