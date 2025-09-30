import SwiftUI
import UserNotifications

class NotificationManager: NSObject, UNUserNotificationCenterDelegate, ObservableObject {

    var navigationManager: NavigationManager?
    let gcmMessageIDKey = "gcm.message_id"

    @Published var alert = false

    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    // For active app
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let userInfoDict = notification.request.content.userInfo as NSDictionary
        let currentChannelId = NavigationManager.shared.currentChannelId
        let currentChannelType = NavigationManager.shared.currentChannelType
        let notificationChannelId = userInfoDict["channelId"] as? String

        let shouldDisplayNotification: Bool = {
            guard let currentChannelId = currentChannelId else {
                return true
            }
            if currentChannelId != notificationChannelId {
                return true
            }
            switch currentChannelType {
            case .privateChat:
                return false
            default:
                return false
            }
        }()

        if shouldDisplayNotification {
            completionHandler([[.banner, .badge, .sound]])
        } else {
            print("Notification will NOT be displayed: \(currentChannelId ?? "nil")")
            completionHandler([])
        }
        NavigationManager.shared.currentChannelId = nil
        print("currentChannelId is now reset to nil.")
    }

    // swiftlint:enable line_length
    // For inactive app
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo

        if let navigationManager = navigationManager,
           let channelId = userInfo["channelId"] as? String,
           let channelTypeAsString = userInfo["channelType"] as? String,
           let channelType = NavigationManager.ChannelType(rawValue: channelTypeAsString) {
            navigationManager.currentChannelId = channelId
            navigationManager.currentChannelType = channelType
            navigationManager.navigate(mainView: .chats)
        }

        completionHandler()

        // FIXME: This isn't supposed to be this way but it works for now!:)
        // No time in previous project to fix this (previous groups made this)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if  let channelId = userInfo["channelId"] as? String,
                let channelTypeAsString = userInfo["channelType"] as? String,
                let channelType = NavigationManager.ChannelType(rawValue: channelTypeAsString) {
                self.navigationManager?.currentChannelId = channelId
                self.navigationManager?.currentChannelType = channelType
                self.navigationManager?.navigate(mainView: .chats)
            }
        }
    }
}
