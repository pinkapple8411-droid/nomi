import Foundation

protocol UserService {
    func getUid() -> String

    func getProfileImageResourceUrl(_ completion: @escaping (String) -> Void)
}
