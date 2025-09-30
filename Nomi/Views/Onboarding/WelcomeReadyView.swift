import SwiftUI
import Foundation

struct WelcomeReadyView: View {

    @EnvironmentObject var appState: AppState
    @EnvironmentObject var onboardingController: OnboardingController

    var body: some View {
        VStack {
            Image("jess_josie_joy_strand")
                .resizable()
                .scaledToFit()
                .frame(width: UIScreen.main.bounds.width * 0.8)

            VStack(alignment: .center, spacing: 10) {
                Text(NSLocalizedString("complete_registration", comment: ""))
                    .font(.largeTitle)
                Text(String(format: NSLocalizedString("onboarding_completed", comment: ""), onboardingController.firstName))

                    .foregroundColor(Color.black)
            }
            Spacer()
            CustomButton(
                NSLocalizedString("complete", comment: ""),
                action: {
                    appState.userProfile?.next()
                    appState.firebaseController!.updateUserProfile()
                },
                disabled: false
            )

        }
    }
}
