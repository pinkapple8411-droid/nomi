import Foundation

enum NomiError: Error {

    case firebaseControllerNotInitializedProperly

    case channelAlreadyExists
    case channelNotCreated

    case createGroupNoUsers
    case createGroupNoName
    case createGroupNameExceedsLimit

    case saveError
    case loadScreenError

    case guardError(_ stackTrace: String)
    case unexpected(code: Int)
}

extension NomiError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .firebaseControllerNotInitializedProperly:
            return NSLocalizedString(
                "De FirebaseController is niet goed geinitialiseerd.",
                comment: "Wrong init() for FirebaseController")
        case .channelAlreadyExists:
            return NSLocalizedString(
                "Een kanaal met deze instellingen en/of gebruikers bestaat al.",
                comment: "Channel already exists.")
        case .channelNotCreated:
            return NSLocalizedString(
                "Er is iets fout gegaan tijdens het aanmaken van de Chat.",
                comment: "Channel not created.")
        case .createGroupNoUsers:
            return NSLocalizedString(
                "Er moet minimaal 1 andere gebruiker geselecteerd zijn om verder te kunnen gaan.",
                comment: "No users selected.")
        case .createGroupNoName:
            return NSLocalizedString(
                "Om een groep te maken moet je een groeps naam opgeven..",
                comment: "No group name.")
        case .createGroupNameExceedsLimit:
            return NSLocalizedString("Een groepsnaam mag maximaal 20 tekens bevatten", comment: "Groupname exceeds 20 character limit")
        case .saveError:
            return NSLocalizedString(
                "Er ging iets fout tijdens het opslaan van de gegevens.",
                comment: "Data not saved.")
        case .loadScreenError:
            return NSLocalizedString(
                "Er ging iets fout tijdens het laden van dit scherm.",
                comment: "Screen did not load.")
        case .guardError(let stackTrace):
            return NSLocalizedString(
                "Er is een fout opgetreden in een guard: \(stackTrace)",
                comment: "Error in guard: \(stackTrace)")
        case .unexpected(let code):
            return NSLocalizedString(
                "Er is een onverwachte fout opgetreden. (\(code)",
                comment: "Unexpected Error(\(code)")
        }
    }
}

extension NomiError {
    var isFatal: Bool {
        if case .unexpected = self { return true } else { return false }
    }
}
