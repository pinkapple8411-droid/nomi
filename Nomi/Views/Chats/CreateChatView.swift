import SwiftUI

struct CreateChatView: View {
    var viewModel: ChatsViewModel
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController
    @Environment(\.presentationMode) private var presentationMode
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var chatController: ChatController

    @State private var isShowingCreateGroupSheet = false
    @State private var isShowingJoinGroupSheet = false

    var body: some View {
        PageWrapper(
            toolbar: {
                ToolBar(
                    title: NSLocalizedString("create_new_chat", comment: ""),
                    fontSize: Font.largeTitle,
                    style: .buttonTitleButton,
                    leftButton: {
                        Button {
                            if chatController.usersSelected {
                                viewModel.creatingChat = false
                            } else {
                                chatController.usersSelected = true
                            }
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .foregroundColor(Color.black)
                        }
                    }
                )
                .padding(.top, 40)
            },
            content: {
                VStack {
                    if chatController.usersSelected && appState.userProfile!.canPrivateChat {
                        VStack {
                            Button {
                                isShowingCreateGroupSheet = true
                            } label: {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                    Text(NSLocalizedString("create_groupchat_new", comment: ""))
                                    Spacer()
                                }
                                .padding(.horizontal, 10)
                            }
                            .frame(height: 50)
                            .foregroundColor(Color("peacockBlue"))
                            .background(Color("nomi_appbar"))
                            .cornerRadius(8)
                            .accessibilityIdentifier("makeNewGroupChatButton")

                            Button {
                                isShowingJoinGroupSheet = true
                            } label: {
                                HStack {
                                    Image(systemName: "person.3.fill")
                                    Text("participate_existing_group")
                                    Spacer()
                                }
                                .padding(.horizontal, 10)
                            }
                            .frame(height: 50)
                            .foregroundColor(Color("peacockBlue"))
                            .background(Color("nomi_appbar"))
                            .cornerRadius(8)
                        }
                        usersView
                    }
                }
                .padding(.vertical, 20)
            }
        )
        .onDisappear {
            chatController.reset()
            viewModel.creatingChat = false
        }
        .sheet(isPresented: $isShowingJoinGroupSheet) {
            JoinExistingGroupChatView(viewModel: viewModel, isShowingJoinGroupSheet: $isShowingJoinGroupSheet)
        }
        .sheet(isPresented: $isShowingCreateGroupSheet) {
            CreateGroupChatView(viewModel: viewModel, isShowingCreateGroupSheet: $isShowingCreateGroupSheet)
        }
    }

    fileprivate var usersView: some View {
        ScrollView {
            VStack {
                ForEach(appState.userProfiles.values.filter { $0.canPrivateChat && appState.checkIsParent(userId: $0.id) }, id: \.id) { userProfile in
                    let hasBlocked = appState.hasBlocked[userProfile.id] != nil
                    let isBlocked = appState.isBlocked[userProfile.id] != nil
                    if !hasBlocked && !isBlocked {
                        Button {
                            chatController.alertItem = userProfile
                            chatController.showCreateChannelAlert.toggle()
                        } label: {
                            LargeUserItem(userProfile: userProfile, button: {
                                Image(systemName: "chevron.right")
                                    .font(.title2)
                                    .foregroundColor(Color.gray)
                            })
                        }
                    }
                }
            }
            .padding(.vertical, 20)
            .alert(isPresented: $chatController.showCreateChannelAlert) {
                if appState.userProfile!.canPrivateChat {
                    Alert(
                        title: Text("\(NSLocalizedString("create_chat_view_start_chat_with", comment: "")) \(chatController.alertItem?.firstName ?? "")?"),
                        primaryButton: .default(Text(NSLocalizedString("create_chat_view_yes", comment: ""))) {
                            if chatController.alertItem?.canPrivateChat == true {
                                chatController.createChannel(chatController.alertItem!)
                                viewModel.creatingChat = false
                            }
                        },
                        secondaryButton: .cancel(Text(NSLocalizedString("create_chat_view_no", comment: "")))
                    )
                } else {
                    Alert(
                        title: Text(NSLocalizedString("", comment: "")),
                        message: Text(NSLocalizedString("chat_view_has_private_not_allowed", comment: "")),
                        dismissButton: .default(Text(NSLocalizedString("Oké", comment: "")))
                    )
                }
            }
        }
    }
}
