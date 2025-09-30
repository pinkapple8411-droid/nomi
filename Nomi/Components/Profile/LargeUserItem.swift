import SwiftUI

struct LargeUserItem<Button: View>: View {

    @EnvironmentObject var appState: AppState
    var button: Button
    var userProfile: UserProfile
    var isChecked: Bool = false
    var isRequest: Bool = false

    init(
        userProfile: UserProfile,
        isChecked: Bool = false,
        isRequest: Bool = false,
        @ViewBuilder button: () -> Button = { EmptyView() }
    ) {
        self.userProfile = userProfile
        self.isChecked = isChecked
        self.isRequest = isRequest
        self.button = button()
    }

    var body: some View {
        VStack(alignment: .center) {
            HStack {
                CustomImage(imageResource: appState.avatar(forUserProfile: userProfile))
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                    .clipShape(Circle())
                VStack {
                    if isRequest {
                        Text(userProfile.firstName)
                            .font(Font.subTitle)
                            .foregroundColor(.black)

                        Spacer()
                    } else {
                        VStack {
                            HStack {
                                Text(userProfile.firstName)
                                    .font(Font.subTitle)
                                    .foregroundColor(.black)

                                Spacer()
                            }
                            if userProfile.isParent {
                                HStack {
                                    Image(systemName: "figure.and.child.holdinghands")
                                    if !userProfile.children.isEmpty {
                                        Text(userProfile.children.joined(separator: ", "))
                                    }
                                    Spacer()
                                }
                            } else {
                                HStack {
                                    Text(appState.description(forUserProfile: userProfile))
                                        .font(.subheadline)

                                    Spacer()
                                }
                            }
                        }.frame(height: 48)
                    }

                }
                button
                    .padding(.leading, 10)
            }
            Divider()
        }.foregroundColor(Color.gray)
    }
}
