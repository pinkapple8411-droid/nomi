import SwiftUI

struct LoginView: View {
    @ObservedObject private var loginController = LoginController()

    var body: some View {
        GeometryReader { geometry in
            PageWrapper(
                toolbar: {
                    ToolBar(
                        title: NSLocalizedString("app_name", comment: ""),
                        imageName: "",
                        style: .buttonTitleButton
                    )
                },
                content: {
                    VStack {
                        Image("jess_juicht")
                            .resizable()
                            .scaledToFit()
                            .frame(height: geometry.size.height * 0.2)

                        VStack(spacing: 16) {
                            TextInput(text: $loginController.email,
                                          placeHolderText: NSLocalizedString("login_content_email", comment: ""),
                                          textAlign: .center)
                                .modifier(PasswordInputModifier())
                                .accessibilityIdentifier("LoginEmailInput")

                            TextInput(text: $loginController.password,
                                          placeHolderText: NSLocalizedString("login_content_password", comment: ""),
                                          textAlign: .center,
                                          isPasswordType: true)
                                .modifier(PasswordInputModifier())
                                .accessibilityIdentifier("LoginPasswordInput")

                            Text(loginController.error)
                                .foregroundColor(.red)
                                .accessibilityIdentifier("LoginError")
                        }
                        .frame(maxWidth: .infinity)

                        Spacer()

                        CustomButton(
                            NSLocalizedString("Inloggen", comment: ""),
                            action: loginController.login,
                            disabled: loginController.emptyCredentials()
                        )
                        .padding(.bottom, 50)
                        .accessibilityIdentifier("LoginButton")
                    }
                }
            )
        }
    }
}
