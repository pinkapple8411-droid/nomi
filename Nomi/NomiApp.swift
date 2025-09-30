import SwiftUI

@main
struct NomiApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    @StateObject private var appState = AppState()
    @StateObject private var firebaseController = FirebaseController()
    @StateObject private var notificationManager = NotificationManager()
    @StateObject private var navigationManager = NavigationManager()
    @StateObject private var channelController = ChannelController()
    @StateObject private var notificationDelegate = NotificationDelegate()
    @StateObject private var onboardingController = OnboardingController()
    @StateObject private var chatController = ChatController()
    @StateObject private var profileController = ProfileController()
    @StateObject private var editProfileController = EditProfileController()
    @StateObject private var userController = UserController()
    @StateObject private var eventsController = EventsController()

    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ZStack {
                if appState.user != nil {
                    MainView()
                } else {
                    LoginView()
                }
            }
            .environmentObject(appState)
            .environmentObject(firebaseController)
            .environmentObject(notificationManager)
            .environmentObject(navigationManager)
            .environmentObject(channelController)
            .environmentObject(onboardingController)
            .environmentObject(chatController)
            .environmentObject(profileController)
            .environmentObject(editProfileController)
            .environmentObject(userController)
            .environmentObject(eventsController)
            .environment(\.font, .defaultText)
            .onChange(of: scenePhase) { newPhase in
                if newPhase == .active {
                    setupDependencies()
                }
            }
        }
    }

    // MARK: - Setup Dependencies
    private func setupDependencies() {
        firebaseController.appState = appState
        appState.firebaseController = firebaseController

        profileController.firebaseController = firebaseController
        profileController.appState = appState

        notificationManager.navigationManager = navigationManager
        navigationManager.appState = appState

        chatController.appState = appState
        chatController.firebaseController = firebaseController
        chatController.navigationManager = navigationManager

        userController.fetchUsers()
        userController.fetchCurrentUser()
        channelController.fetchUserChannels()

        appState.listen()

    }
}
