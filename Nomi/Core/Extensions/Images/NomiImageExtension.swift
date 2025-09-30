import Foundation
import UIKit

extension String {
    func verifyUrl (urlString: String?) -> Bool {
        if let urlString = urlString {
            return urlString.starts(with: "https://")
        }

        return false
    }
}
