import Foundation
import SwiftUI

struct ChangePasswordSheet: View {

    @EnvironmentObject var authController: AuthController
    @EnvironmentObject var keyboardManager: KeyboardManager
    @EnvironmentObject var navigationManager: NavigationManager

    @Environment(\.presentationMode) var presentationMode

    @State private var newPassword: String = ""
    @State private var verifyPassword: String = ""

    @State private var shouldShowSuccesAlert: Bool = false

    @Binding var isShowingNewPasswordChange: Bool
    @Binding var isShowingCurrentPasswordChange: Bool

    var body: some View {
        PageWrapper(
            toolbar: {
                ToolBar(
                    title: NSLocalizedString("edit_profile_change_password_header", comment: ""),
                    fontSize: .largeTitle,
                    style: .buttonTitleButton,
                    leftButton: {
                        Button(action: {
                            authController.errorMessage = nil
                            navigationManager.currentChannelId = nil
                            navigationManager.currentMainView = .profile
                            navigationManager.currentChannelType = nil
                            presentationMode.wrappedValue.dismiss()
                            isShowingCurrentPasswordChange = false
                            isShowingNewPasswordChange = false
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
                                authController.changePassword(password: newPassword, verifyPassword: verifyPassword) {
                                    if authController.authState == .succes {
                                        shouldShowSuccesAlert = true
                                    }
                                }
                            } label: {
                                Text(NSLocalizedString("edit_profile_change_password_sheet_change", comment: ""))
                                    .foregroundColor(checkPasswordValidity()  ? Color.gray : Color("nomi_button"))
                            }
                            .disabled(checkPasswordValidity())

                        }
                    }
                )
            },
            content: {
                Form {
                    Section(
                        footer: Text(NSLocalizedString("onboarding_controller_password_requirements", comment: ""))) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(NSLocalizedString("edit_profile_change_password_sheet_new_password", comment: ""))
                                .foregroundColor(.primary)
                                .padding(.top, 10)

                            PasswordInput(
                                text: $newPassword,
                                placeholder: NSLocalizedString("edit_profile_change_password_sheet_new_password_placeholder", comment: "")
                            )
                            .disabled(authController.authState == .loading)
                            .padding(.bottom, 10)
                            .background(Color.clear)

                            Text(NSLocalizedString("edit_profile_change_password_sheet_verify_password", comment: ""))
                                .foregroundColor(.primary)
                                .padding(.top, 10)

                            PasswordInput(
                                text: $verifyPassword,
                                placeholder: NSLocalizedString("edit_profile_change_password_sheet_verify_password_placeholder", comment: "")
                            )
                            .disabled(authController.authState == .loading)
                            .padding(.bottom, 10)
                            .background(Color.clear)

                            if let errorMessage = authController.errorMessage {
                                Text(errorMessage)
                                    .padding(2)
                                    .foregroundColor(Color("nomi_error"))
                                    .transition(.opacity)
                            }
                        }
                    }
                }
            }
        )
        .alert(isPresented: $shouldShowSuccesAlert) {
            Alert(
                title: Text(NSLocalizedString("edit_profile_change_password_sheet_succes_alert_header", comment: "")),
                dismissButton: .default(Text(NSLocalizedString("edit_profile_change_password_sheet_succes_alert_ok", comment: ""))) {
                    shouldShowSuccesAlert = false
                    navigationManager.currentChannelId = nil
                    navigationManager.currentMainView = .profile
                    navigationManager.currentChannelType = nil
                    presentationMode.wrappedValue.dismiss()
                    isShowingCurrentPasswordChange = false
                    isShowingNewPasswordChange = false

                }
            )
        }
        .navigationBarHidden(true)
    }

    private func checkPasswordValidity() -> Bool {
        return newPassword == "" || verifyPassword == "" || newPassword != verifyPassword
    }
}
