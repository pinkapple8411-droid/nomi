import Foundation
import SwiftUI

import FirebaseAuth

struct ProfileChangePasswordView: View {

    @State private var currentPassword: String = ""
    @State private var showChangePasswordSheet: Bool = false
    @Binding var isShowingCurrentPasswordChange: Bool
    @State var isShowingNewPasswordChange: Bool = false

    @StateObject var authController = AuthController()
    @StateObject var keyboardManager = KeyboardManager()

    var body: some View {
        PageWrapper(
            toolbar: {
                ToolBar(
                    title: NSLocalizedString("edit_profile_change_password_header", comment: ""),
                    fontSize: Font.largeTitle,
                    style: .buttonTitleButton,
                    leftButton: {
                        Button(action: {
                            isShowingCurrentPasswordChange = false
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .foregroundColor(.black)
                        }
                    },
                    rightButton: {
                        if authController.authState == .loading {
                            ProgressView()
                        } else {
                            Button {
                                if keyboardManager.isVisibile {
                                    UIApplication.shared.endEditing()
                                }
                                if let emailAdres = FirebaseManager.shared.auth.currentUser?.email {
                                    authController.reAuthenticateUser(with: EmailAuthProvider.credential(withEmail: emailAdres, password: currentPassword)) {
                                        if authController.authState == .succes {
                                            currentPassword = ""
                                            currentPassword = ""
                                            isShowingNewPasswordChange = true
                                            return
                                        }
                                    }
                                }
                            } label: {
                                Text(NSLocalizedString("next", comment: ""))
                                    .foregroundColor((currentPassword.count >= 6) ? Color("nomi_button") : Color.gray)
                            }
                            .disabled(currentPassword.count < 6)
                        }
                    }
                )
                .padding(.top, 30)
            },
            content: {
                Form {
                    Section(
                        header: Text(NSLocalizedString("edit_profile_change_password_content_header", comment: "")),
                        footer: Text(NSLocalizedString("edit_profile_change_password_content_footer", comment: ""))) {
                                PasswordInput(
                                    text: $currentPassword,
                                    placeholder: NSLocalizedString("edit_profile_change_password_content_header", comment: "")
                                )

                                if let errorMessage = authController.errorMessage {
                                    Text(errorMessage)
                                        .padding(2)
                                        .foregroundColor(Color("nomi_error"))
                                        .transition(.opacity)
                                }

                            }
                }
            }
        )
        .navigationBarHidden(true)
        .onAppear {
            if keyboardManager.isVisibile {
                UIApplication.shared.endEditing()
            }
        }
        .sheet(isPresented: $isShowingNewPasswordChange, onDismiss: {
            if keyboardManager.isVisibile {
                UIApplication.shared.endEditing()
            }
        }) {
            ChangePasswordSheet(isShowingNewPasswordChange: $isShowingNewPasswordChange, isShowingCurrentPasswordChange: $isShowingCurrentPasswordChange)
        }
        .environmentObject(authController)
        .environmentObject(keyboardManager)
    }
}
