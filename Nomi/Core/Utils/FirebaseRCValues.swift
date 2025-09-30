import Firebase
import FirebaseRemoteConfig

enum ValueKey: String {
    case hasNomi
}

class RCValues {
    static let sharedInstance = RCValues()

    var loadingDonceCallback: (() -> Void)?
    var fetchComplete = false

    private init() {
        loadDefaultValues()
        fetchCloudValues()
    }

    func loadDefaultValues() {
        let appDefaults: [String: Any?] = [
            ValueKey.hasNomi.rawValue: false
        ]
        RemoteConfig.remoteConfig().setDefaults(appDefaults as? [String: NSObject])
    }

    func activateDebugMode() {
        let settings = RemoteConfigSettings()
        // set to 43200 which is equal to 12 hours. Otherwise Remote Config won't work because of the throttle limit
        settings.minimumFetchInterval = 43200
        RemoteConfig.remoteConfig().configSettings = settings
    }

    func fetchCloudValues() {
        activateDebugMode()

        RemoteConfig.remoteConfig().fetch { [weak self] _, error in
            if let error = error {
                print("Uh-oh. Got an error fetching remote values \(error)")
                return
            }
        }

        RemoteConfig.remoteConfig().activate { _, _ in
            print("Retrieved values from the cloud!")
            let hasNomiBool = RemoteConfig.remoteConfig().configValue(forKey: "hasNomi").boolValue

            self.fetchComplete = true
            DispatchQueue.main.async {
                self.loadingDonceCallback?()
            }
        }
    }
}
