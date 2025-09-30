import Foundation
import SwiftUI

struct AvatarImage: View {

    @State var avatarResource: String?

    var body: some View {
        if avatarResource == "" {
            Image("default_avatar")
                .resizable()
                .aspectRatio(contentMode: .fit)
        } else if let image = avatarResource, UIImage(named: avatarResource ?? "") != nil {
            Image(image)
                .resizable()
                .aspectRatio(contentMode: .fit)
        } else {
            Image("default_avatar")
                .resizable()
                .aspectRatio(contentMode: .fit)
        }
    }
}
