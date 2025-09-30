import Foundation
import UserNotifications

class NotificationDelegate: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    let gcmMessageIDKey = "gcm.message_id"

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let userInfoDict = notification.request.content.userInfo as NSDictionary

        guard
            let channelType = userInfoDict["channelType"] as? String,
            let channelId = userInfoDict["channelId"] as? String else {
            return
        }
        completionHandler([.badge, .banner, .sound])
    }
}
