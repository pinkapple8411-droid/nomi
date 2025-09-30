import Foundation
import SwiftUI
import WrappingHStack
import Combine

struct GroupDetailView: View {
    var viewModel: ChatsViewModel
    @EnvironmentObject var chatController: ChatController
    @State private var showAvatarPicker: Bool = false
    @State private var selectedAvatar: UIImage = UIImage()
    @State private var selectedAvatarName: String = "default_avatar"
    @State private var newGroupName: String = ""
    @State private var newGroupMembers: [String] = []
    @State private var isCreatingGroup: Bool = false
    @State private var isShowingError: Bool = false
    @State private var isShowingSuccess: Bool = false

    var body: some View {
        PageWrapper(
            toolbar: {
                ToolBar(
                    title: NSLocalizedString("create_groupchat_new", comment: ""),
                    fontSize: Font.largeTitle,
                    style: .buttonTitleButton,
                    leftButton: {
                        Button {
                            chatController.showGroupDetailView.toggle()
                        } label: {
                            Image(systemName: "chevron.left")
                                .imageScale(.large)
                                .foregroundColor(Color.black)
                        }
                    }
                )
                .padding(.top, 40)
            },
            content: {
                VStack {
                    Text(chatController.errorMessage)
                    .foregroundColor(.red)
                    ZStack(alignment: .bottomTrailing) {
                        HStack {
                            if let avatar = chatController.selectedAvatar {
                                Image(avatar)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                            } else {
                                Image("default_avatar")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .padding(15)
                            }
                    }
                        .frame(width: 96, height: 96)
                        .clipShape(Circle())
                        .foregroundColor(Color("cerulean"))

                        Image(systemName: "camera.fill")
                            .frame(width: 32, height: 32)
                            .foregroundColor(Color.white)
                            .background(Circle().fill(Color("cerulean")))
                            .overlay(Circle().stroke(Color.white, lineWidth: 3))
                    }
                    .onTapGesture {
                        chatController.showAvatarPicker.toggle()
                    }

                    TextInput(text: $chatController.groupDisplayName, placeHolderText: NSLocalizedString("create_groupchat_display_groupsname", comment: ""), maxLength: 128)
                        .accessibilityIdentifier("groupNameInput")
                    TextInput(text: $chatController.groupDescription, placeHolderText: NSLocalizedString("create_groupchat_display_description", comment: ""))

                    VStack(alignment: .leading) {
                        Text(NSLocalizedString("create_groupchat_display_members", comment: ""))
                            .padding()
                            .font(.largeTitle)

                        WrappingHStack(chatController.selectedUsers, id: \.self) { userProfile in
                            SmallUserItem(avatar: userProfile.avatar, name: userProfile.firstName)
                        }.padding(.leading, 15)
                    }

                    Spacer()

                    CustomButton(
                        NSLocalizedString("create_groupchat_create", comment: ""),
                        action: {
                            chatController.createGroupChannel()
                            viewModel.creatingChat = false
                        },
                        disabled: chatController.groupDisplayName.isEmpty
                    )
                    .accessibilityIdentifier("ConfirmAddNewGroupButton")

                }
            }
        )
        .sheet(isPresented: $chatController.showAvatarPicker) {
            AvatarPicker(
                isOpen: $chatController.showAvatarPicker,
                selected: $selectedAvatar,
                selectedName: $selectedAvatarName,
                action: {
                    chatController.selectedAvatar = selectedAvatarName
                }
            )
        }
    }
}
