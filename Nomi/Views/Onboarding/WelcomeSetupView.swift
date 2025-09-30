import SwiftUI
import Foundation

struct WelcomeSetupView: View {

    @EnvironmentObject var appState: AppState
    @EnvironmentObject var onboardingController: OnboardingController

    var body: some View {
        VStack {
            Image("kankerspoken_logo")
                .aspectRatio(contentMode: .fit)
                .frame(height: 100)

            VStack(alignment: .leading, spacing: 10) {
                Text(String(format: NSLocalizedString("welcome_message", comment: ""), onboardingController.firstName))
                    .font(.largeTitle)
                Text(NSLocalizedString("starting_onboarding", comment: ""))
                    .foregroundColor(Color.black)
            }

            Spacer()
            CustomButton(NSLocalizedString("next", comment: ""),
               action: {
                    appState.userProfile?.next()
                }
            )
        }
        .onAppear {
            onboardingController.configure()
        }
    }
}
