import SwiftUI

struct OnboardingView: View {

    @EnvironmentObject var onboardingController: OnboardingController
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController

    @State private var progress: Float = 0
    @State private var total: Float = 1.0

    private var title: String {
        switch appState.userProfile?.onboardingPhase {
        case .welcomeSetup:
            return NSLocalizedString("app_name", comment: "")
        case .changePassword:
            return NSLocalizedString("edit_profile_security_content_change_password", comment: "")
        case .personalInfo:
            return NSLocalizedString("who_are_you", comment: "")
        case .completed:
            return "onboarding Completed"
        case .welcomeReady:
            return NSLocalizedString("app_name", comment: "")
        case .none:
            return ""
        }
    }

    var body: some View {
        PageWrapper(
            toolbar: {
                ToolBar(
                    title: title,
                    fontSize: Font.largeTitle,
                    style: .buttonTitleButton
                )
            },
            content: {
                Group {
                    switch appState.userProfile?.onboardingPhase {
                    case .welcomeSetup:
                        WelcomeSetupView()
                            .environmentObject(onboardingController)
                            .environmentObject(appState)
                    case .changePassword:
                        ChangePasswordView()
                            .environmentObject(onboardingController)
                            .environmentObject(appState)
                    case .personalInfo:
                        AddPersonalInfoView(id: FirebaseUserService.shared.getUid())
                            .environmentObject(onboardingController)
                            .environmentObject(appState)
                    case .welcomeReady:
                        WelcomeReadyView()
                    case .completed, .none:
                        EmptyView()
                    }

                    if appState.userProfile?.onboardingPhase != .completed && appState.userProfile?.onboardingPhase != nil {
                        ProgressView(value: progress, total: total)
                            .progressViewStyle(LinearProgressViewStyle())
                            .padding()
                            .animation(.easeInOut(duration: 0.2), value: progress)
                    }
                }
            }
        )
        .onAppear {
            onboardingController.appState = appState
            onboardingController.firebaseController = firebaseController
            updateProgress()
        }

        .onChange(of: appState.userProfile?.onboardingPhase) { _ in
            updateProgress()
        }
    }

    private func updateProgress() {
        switch appState.userProfile?.onboardingPhase {
        case .welcomeSetup:
            total = 1.0
            progress = 0.05
        case .changePassword:
            total = 1.0
            progress = 0.33
        case .personalInfo:
            total = 1.0
            progress = 0.66
        case .welcomeReady:
            total = 1.0
            progress = 1.0
        case .completed:
            total = 1.0
            progress = 1.0
        case .none:
            total = 1.0
            progress = 0
        }
    }
}
