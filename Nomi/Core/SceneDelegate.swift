import UIKit

class SceneDelegate: NSObject, UIWindowSceneDelegate, ObservableObject {

    @Published var channelId: String?
    @Published var channelType: NavigationManager.ChannelType?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {

        if let notificationResponse = connectionOptions.notificationResponse {
            let userInfo = notificationResponse.notification.request.content.userInfo

            if let channelId = userInfo["channelId"] as? String,
               let channelTypeAsString = userInfo["channelType"] as? String,
               let channelType = NavigationManager.ChannelType(rawValue: channelTypeAsString) {
                self.channelId = channelId
                self.channelType = channelType
            }
        }
    }
}
