import Foundation
import SwiftUI
import FirebaseAuth

struct MainView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var onboardingController: OnboardingController
    @EnvironmentObject var chatController: ChatController
    @EnvironmentObject var channelController: ChannelController

    @State var selectedTab: Tabs = .home
    @State var screenSize = UIScreen.main.bounds.size
    @State var refreshId = UUID()

    var body: some View {
        if appState.userProfile?.onboardingPhase != .completed {
            OnboardingView()
        } else if let userProfile = appState.userProfile {
            var tabViews: [(tab: Tabs, view: AnyView)] {
                [
                    (Tabs.home, AnyView(HomeView())),
                    (Tabs.chats, AnyView(ChatsView())),
                    (Tabs.community, AnyView(FacebookView())),
                    (Tabs.events, AnyView(EventsView())),
                    (Tabs.info, AnyView(InfoView(startPage: true, infoChildren: appState.infoChildren)))
                ]
            }

            VStack(alignment: .leading, spacing: 0) {
                GeometryReader { _ in
                    ZStack {
                        TabView(selection: $selectedTab) {
                            ForEach(tabViews, id: \.tab) { item in
                                if item.tab == Tabs.info {
                                    item.view
                                        .tag(item.tab)
                                } else {
                                    item.view
                                        .tag(item.tab)
                                        .id(refreshId)
                                }

                            }
                        }
                        .frame(height: UIScreen.main.bounds.height)
                        TabBar(selectedTab: $selectedTab, refreshId: $refreshId)
                            .position(x: screenSize.width / 2, y: screenSize.height - 40)
                    }
                    .edgesIgnoringSafeArea(.all)
                }
            }
            .onChange(of: navigationManager.currentMainView) { _ in
                selectedTab = navigationManager.currentMainView
            }
            .onAppear {
                selectedTab = navigationManager.currentMainView
            }
            .edgesIgnoringSafeArea(.bottom)
        } else {
            EmptyView()
        }
    }
}
