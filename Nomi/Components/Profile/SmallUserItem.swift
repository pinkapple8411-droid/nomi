import SwiftUI

struct SmallUserItem: View {

    var avatar: String
    var name: String
    var canClick: Bool = true

    var body: some View {
        VStack {
            CustomImage(imageResource: avatar)
                .frame(width: 64, height: 64)
                .clipShape(Circle())
                .opacity(canClick ? 1.0 : 0.5)
            Text(name)
                .opacity(canClick ? 1.0 : 0.5)
        }
        .frame(width: 80, height: 80)
        .padding(5)
    }
}
