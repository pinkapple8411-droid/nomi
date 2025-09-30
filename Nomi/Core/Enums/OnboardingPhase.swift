extension UserProfile {

    enum OnboardingPhase: String, CaseIterable {
        case welcomeSetup
        case changePassword
        case personalInfo
        case welcomeReady
        case completed
    }
}
