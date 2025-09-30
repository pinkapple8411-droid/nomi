import SwiftUI

struct CreateGroupChatView: View {
    var viewModel: ChatsViewModel
    @Binding var isShowingCreateGroupSheet: Bool
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController
    @EnvironmentObject var chatController: ChatController

    @State private var openCamera: Bool = false
    @State private var changeProfileImage: Bool = false
    @State private var showImageCropper: Bool = false
    @State private var selectedImageToCrop = UIImage()

    var body: some View {
        PageWrapper(
            toolbar: {
                ToolBar(
                    title: NSLocalizedString("create_groupchat_new", comment: ""),
                    fontSize: Font.largeTitle,
                    style: .buttonTitleButton,
                    leftButton: {
                        Button {
                            isShowingCreateGroupSheet = false
                            chatController.selectedUsers = []
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .foregroundColor(Color.black)
                        }
                    },
                    rightButton: {
                        if chatController.selectedUsers.count > 0 {
                            Button {
                                    chatController.createGroupNextStep()
                            } label: {
                                Text(NSLocalizedString("next", comment: ""))
                                    .foregroundColor(Color("peacockBlue"))
                            }
                            .accessibilityIdentifier("NextStepCreatingGroupchatButton")
                        } else {
                            Text(NSLocalizedString("next", comment: ""))
                                .foregroundColor(Color.gray)
                        }
                    }
                )
                .padding(.top, 40)
            },
            content: {
                VStack {
                    Text(chatController.errorMessage)
                        .foregroundColor(Color.red)
                    ForEach(appState.userProfiles.values.filter { $0.canPrivateChat && appState.checkIsParent(userId: $0.id) }, id: \.id) { userProfile in
                        let hasBlocked = appState.hasBlocked[userProfile.id] != nil
                        let isBlocked = appState.isBlocked[userProfile.id] != nil
                        if !hasBlocked && !isBlocked {
                            LargeUserItem(
                                userProfile: userProfile,
                                button: {
                                    Button {
                                        chatController.selectUser(userProfile: userProfile)
                                    } label: {
                                        Image(systemName: chatController.isSelected(userProfile: userProfile)
                                              ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(Color("peacockBlue"))
                                        .font(.title)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .animation(.easeIn(duration: 0.2))
                                    .accessibilityIdentifier("Choosing \(userProfile.firstName)")
                                }
                            )
                        }
                    }
                }
                .padding(.vertical, 20)
            }
        )
        .sheet(isPresented: $chatController.showGroupDetailView) {
            GroupDetailView(viewModel: viewModel)
        }
    }
}
