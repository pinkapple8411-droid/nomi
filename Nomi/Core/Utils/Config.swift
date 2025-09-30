import Foundation

struct Config {
    static var apiURL: String {
        guard let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
              let dict = NSDictionary(contentsOfFile: path),
              let apiUrl = dict["API_URL"] as? String else {
            fatalError("API_URL not found in GoogleService-Info.plist")
        }
        return apiUrl
    }
}
