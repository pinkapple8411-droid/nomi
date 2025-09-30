import UIKit
import Firebase
import FirebaseCore
import FirebaseAuth
import FirebaseMessaging
import SDWebImageWebPCoder

// MARK: AppDelegate
class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    let gcmMessageIDKey = "gcm.message_id"
    var notificationToken = ""

    private(set) static var shared: AppDelegate?

    override init() {
        super.init()
        AppDelegate.shared = self

        let webPCoder = SDImageWebPCoder.shared
        SDImageCodersManager.shared.addCoder(webPCoder)
        SDWebImageDownloader.shared.setValue("image/*,*/*;q=0.8", forHTTPHeaderField: "Accept")
    }

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        if #available(iOS 10.0, *) {
            UNUserNotificationCenter.current().delegate = self
            let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
            UNUserNotificationCenter.current().requestAuthorization(options: authOptions) { _, _ in }
        } else {
            let settings: UIUserNotificationSettings = UIUserNotificationSettings(types: [.alert, .badge, .sound], categories: nil)
            application.registerUserNotificationSettings(settings)
        }

        application.registerForRemoteNotifications()
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        Messaging.messaging().delegate = self

        return true
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        print("Registered for Apple Remote Notifications")
        Messaging.messaging().setAPNSToken(deviceToken, type: .unknown)

        if let notToken = Messaging.messaging().fcmToken {
            notificationToken = notToken
            guard let id = FirebaseManager.shared.auth.currentUser?.uid else { return }
            Database.database().reference().child("users/\(id)/notificationTokens/\(notToken)").setValue(true)
        }
    }

    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        _ = FirebaseManager.shared
        _ = RCValues.sharedInstance
        return true
    }

    // MARK: UISceneSession Lifecycle
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let sceneConfig = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        sceneConfig.delegateClass = SceneDelegate.self
        return sceneConfig
    }

    // MARK: Push Notification Handling
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let userInfo = notification.request.content.userInfo
        completionHandler([[.alert, .badge, .sound]])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        if let channelId = userInfo["channelId"] as? String {
            navigateToChat(with: channelId)
        }
        completionHandler()
    }

    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        if let channelId = userInfo["channelId"] as? String {
            navigateToChat(with: channelId)
        }

        completionHandler(.newData)
    }

    private func navigateToChat(with channelId: String) {
        Database.database().reference().child("channels/\(channelId)").observeSingleEvent(of: .value) { snapshot in
            guard let chatData = snapshot.value as? [String: Any],
                  let chatTypeString = chatData["chatType"] as? String,
                  let chatType = NavigationManager.ChannelType(rawValue: chatTypeString) else {
                print("Error: Failed to retrieve or parse chat type.")
                return
            }

            DispatchQueue.main.async {
                NavigationManager.shared.currentChannelId = channelId
                NavigationManager.shared.currentChannelType = chatType
                NavigationManager.shared.shouldRefreshChat = true
            }
        }
    }
}

// MARK: Firebase Messaging Delegate
extension AppDelegate: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        if let fcmToken = fcmToken {
            let dataDict: [String: String] = ["token": fcmToken]
            NotificationCenter.default.post(name: Notification.Name("FCMToken"), object: nil, userInfo: dataDict)

            guard let id = FirebaseManager.shared.auth.currentUser?.uid else { return }
            Database.database().reference().child("users/\(id)/notificationTokens/\(fcmToken)").setValue(true)
        }
    }
}
