import SwiftUI

struct JoinGroupChatItem: View {
    var groupChannel: GroupChannel

    var body: some View {
        VStack {
            HStack {
                CustomImage(imageResource: groupChannel.avatar)
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                    .clipShape(Circle())
                HStack {
                    VStack(alignment: .leading) {
                        Text(groupChannel.displayName)
                            .font(.subTitle)
                        Text(groupChannel.description)
                            .font(.caption)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.title2)
                        .foregroundColor(.gray)
                }
            }.frame(height: 60)
            Divider()
        }.foregroundColor(Color.black)
    }
}
