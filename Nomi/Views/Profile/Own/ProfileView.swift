import SwiftUI
import WrappingHStack

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController
    @EnvironmentObject var profileController: ProfileController
    @Environment(\.presentationMode) var presentationMode

    var userProfile: UserProfile

    @StateObject var viewModel = UserViewModel()

    @State var isOpen = true
    @State private var showPasswordChangeSheet: Bool = false
    @State private var showBottomMenu: Bool = false
    @State private var showReportSheet: Bool = false
    @State private var showEditProfileSheet: Bool = false

    var body: some View {
        PageWrapper(
            toolbar: {
                ToolBar(
                    title: NSLocalizedString("profile_info_title", comment: ""),
                    imageName: "joy_en_josie_kijken",
                    style: .buttonTitleIconButton,
                    leftButton: {
                        Button {
                            self.presentationMode.wrappedValue.dismiss()
                        } label: {
                            Image(systemName: "chevron.left")
                                .imageScale(.large)
                        }
                    },
                    rightButton: {
                        Button(action: {
                            showBottomMenu.toggle()
                        }) {
                            Image(systemName: "ellipsis.circle")
                                .imageScale(.large)
                                .foregroundColor(Color.black)
                        }
                        .accessibilityIdentifier("ToggleMenuProfile")
                        .actionSheet(isPresented: $showBottomMenu) {
                            ActionSheet(
                                title: Text(NSLocalizedString("perform_action_text", comment: "")),
                                buttons: [
                                    // TODO: Rapporteren uitwerken
//                                    .default(Text("Rapporteren probleem")) {
//                                        showReportSheet = true
//                                        showBottomMenu = false
//                                    },
                                    .default(Text(NSLocalizedString("edit_profile_security_content_change_password", comment: ""))) {
                                        showPasswordChangeSheet = true
                                        showBottomMenu = false
                                    },
                                    .default(Text(NSLocalizedString("sign_out", comment: ""))) {
                                        profileController.showSignOutAlert.toggle()
                                        showBottomMenu = false
                                    },
                                    .cancel {
                                        showBottomMenu = false
                                    }
                                ]
                            )
                        }
                        .alert(isPresented: $profileController.showSignOutAlert) {
                            return Alert(title: Text(NSLocalizedString("profile_info_alert", comment: "")),
                                         primaryButton: .destructive(Text(NSLocalizedString("sign_out", comment: "")), action: {
                                firebaseController.signOut()
                            }),
                                  secondaryButton: .cancel(Text(NSLocalizedString("cancel", comment: "")))
                            )
                        }
                    }
                )
            },
            content: {
                VStack {
                    VStack(alignment: .leading) {
                        HStack {
                            if let avatarURL = viewModel.user?.avatar, !avatarURL.isEmpty {
                                CustomImage(imageResource: avatarURL)
                                    .frame(width: 96, height: 96)
                                    .clipShape(Circle())
                                    .id(avatarURL)
                            } else {
                                Image(systemName: "person.circle.fill")
                                    .resizable()
                                    .frame(width: 96, height: 96)
                                    .foregroundColor(.gray)
                            }
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Image(systemName: "person")
                                        .aspectRatio(contentMode: .fit)

                                    Text("\(viewModel.user?.firstName ?? "") \(viewModel.user?.lastName ?? "")")
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                HStack {
                                    Image(systemName: "calendar")
                                        .aspectRatio(contentMode: .fit)
                                    if let birthdate = viewModel.user?.birthdate {
                                        Text("\(AppState.calculateAge(from: birthdate) ?? 0) jaar oud")
                                    }
                                }
                                HStack {
                                    Image(systemName: "mappin.and.ellipse")
                                        .aspectRatio(contentMode: .fit)

                                    Text(viewModel.user?.city ?? "")
                                }
                            }
                        }
                        .padding(.bottom, 16)
                        VStack(alignment: .leading, spacing: 20) {
                            if let user = viewModel.user, user.isParent {
                                Divider()
                                VStack(alignment: .leading, spacing: 5) {
                                    HStack {
                                        Image(systemName: "figure.and.child.holdinghands")
                                        Text(NSLocalizedString("my_children", comment: ""))
                                    }
                                    ForEach(user.children, id: \.self) { child in
                                        Text(child).font(.defaultText)
                                    }
                                }
                            }
                            Divider()
                            VStack(alignment: .leading, spacing: 5) {
                                Text(NSLocalizedString("profile_info_bio", comment: ""))
                                    .font(.subTitle)
                                Text(viewModel.user?.bio ?? "")
                            }
                            Divider()
                            VStack(alignment: .leading, spacing: 5) {
                                Text(NSLocalizedString("profile_info_hobbies", comment: ""))
                                    .font(.subTitle)

                                Text(String(viewModel.user?.hobbies.joined(separator: ", ") ?? ""))
                            }
                        }
                        Spacer()
                    }
                    .onAppear {
                        viewModel.listenToRealtimeDatabase()
                    }
                    .onDisappear {
                        viewModel.stopListening()
                    }
                }
                CustomButton(
                    NSLocalizedString("profile_edit_btn", comment: ""),
                    action: {
                        showEditProfileSheet = true
                    }
                )
                .accessibilityIdentifier("editProfileButton")
            }
        )
        .navigationBarHidden(true)
        .sheet(isPresented: $showReportSheet) {
            ReportProblemView()
        }
        .sheet(isPresented: $showEditProfileSheet) {
            EditProfileView(viewModel: viewModel, showEditProfileSheet: $showEditProfileSheet)
        }
        .sheet(isPresented: $showPasswordChangeSheet) {
            ProfileChangePasswordView(isShowingCurrentPasswordChange: $showPasswordChangeSheet)
        }
    }
}
