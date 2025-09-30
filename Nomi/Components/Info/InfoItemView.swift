import SwiftUI

struct InfoItemView: View {

    @State var title: String = ""
    @State var childrenCount: CGFloat = 0
    @State var icon: String?

    var body: some View {
        VStack {
            HStack {
                Text(title)
                    .font(.largeTitle)
                if let iconName = icon, !iconName.isEmpty {
                    CustomImage(imageResource: iconName)
                        .frame(width: 60, height: 60)
                        .foregroundColor(Color.black)
                }
                Spacer()
                Image(systemName: childrenCount > 0 ? "arrow.right" : "link")
                    .imageScale(.large)
            }
            .frame(height: 60)
            Divider()
        }

    }
}
