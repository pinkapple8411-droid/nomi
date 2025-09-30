import SwiftUI

extension OnboardingView {
    struct ChangePasswordView: View {
        @State private var agreedToTerms: Bool = false
        @State private var agreeToPrivacyPolicy: Bool = false

        @EnvironmentObject var onboardingController: OnboardingController

        var body: some View {

            VStack {

                passwordTextFields
                Text(onboardingController.error)
                    .foregroundColor(.red)
                    .padding()
                Spacer()
                Toggle(isOn: $agreedToTerms) {
                    Text(NSLocalizedString("edit_profile_change_password_sheet_accept_policy", comment: ""))
                        .foregroundColor(.black)

                    Link(NSLocalizedString("edit_profile_change_password_sheet_privacy", comment: ""), destination: URL(string: "https://www.kankerspoken.nl/privacyverklaring/")!)
                }
                Toggle(isOn: $agreeToPrivacyPolicy) {
                    Text(NSLocalizedString("edit_profile_change_password_sheet_accept_policy", comment: ""))
                        .foregroundColor(.black)

                    Link(NSLocalizedString("user_policy", comment: ""), destination: URL(string: "https://www.kankerspoken.nl/wp-content/uploads/2024/09/Gebruikersvoorwaarden-contact-app-2024.pdf")!)
                }

                Spacer()
                CustomButton(NSLocalizedString("next", comment: ""),
                           action: onboardingController.changePassword,
                           disabled: onboardingController.disabled || !(agreedToTerms && agreeToPrivacyPolicy)
                )
            }
        }

        var passwordTextFields: some View {
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(NSLocalizedString("change_password_caption_old_pass", comment: ""))

                    TextInput(text: $onboardingController.oldPassword,
                                  placeHolderText: NSLocalizedString("change_password_hint_old_pass", comment: ""),
                                  textAlign: .center,
                                  isPasswordType: true)
                    .modifier(PasswordInputModifier())
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text(NSLocalizedString("change_password_caption_new_pass", comment: ""))

                    TextInput(text: $onboardingController.password,
                                  placeHolderText: NSLocalizedString("change_password_hint_new_pass", comment: ""),
                                  textAlign: .center,
                                  isPasswordType: true)
                    .modifier(PasswordInputModifier())
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text(NSLocalizedString("change_password_caption_confirm_pass", comment: ""))

                    TextInput(text: $onboardingController.confirmPassword,
                                  placeHolderText: NSLocalizedString("change_password_hint_confirm_pass", comment: ""),
                                  textAlign: .center,
                                  isPasswordType: true)
                    .modifier(PasswordInputModifier())
                }
            }
        }
    }
}
