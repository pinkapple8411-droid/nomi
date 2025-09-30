import Foundation
import SwiftUI

struct CustomImage: View {
    @State var imageResource: String

    func verifyUrl (urlString: String?) -> Bool {
        if let urlString = urlString {
            return urlString.starts(with: "https://")
        }
        return false
    }

    var body: some View {
        Group {
            if !imageResource.isEmpty && verifyUrl(urlString: imageResource) {
                AnyView(NetworkImage(networkURL: imageResource))
            } else {
                AnyView(AvatarImage(avatarResource: imageResource))
            }
        }
    }
}
