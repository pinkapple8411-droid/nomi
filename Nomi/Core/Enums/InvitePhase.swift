extension UserProfile {
    enum InvitePhase: String, CaseIterable {
        case requested
        case invited
        case accepted
        case privateChat
        case general
    }
}
