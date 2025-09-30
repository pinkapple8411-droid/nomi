import UIKit
import SwiftUI

class ImageCache {
    static let shared = ImageCache()
    private var cache = [String: UIImage]()

    private init() {}

    func image(forKey key: String) -> UIImage? {
        return cache[key]
    }

    func setImage(_ image: UIImage, forKey key: String) {
        cache[key] = image
    }
}
