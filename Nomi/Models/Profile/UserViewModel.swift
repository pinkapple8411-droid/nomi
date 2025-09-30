import SwiftUI
import FirebaseDatabase

class UserViewModel: ObservableObject {
    @Published var user: UserProfile?

    private lazy var databasePath: DatabaseReference? = {
        let ref = Database.database().reference().child("users").child(FirebaseUserService.shared.getUid())
        return ref
    }()

    func listenToRealtimeDatabase() {
        guard let databasePath = databasePath else {
            return
        }

        databasePath.observe(DataEventType.value) { snapshot in
            UserProfile(snapshot: snapshot) { userProfile in
                if let profile = userProfile {
                    // Since publishing changes from background threads is not allowed. Schedule the block to be executed on the main thread.
                    DispatchQueue.main.async {
                        self.user = profile
                    }
                }
            }
        }

        FirebaseManager.shared.database.child("admin-info").child(FirebaseUserService.shared.getUid()).child("birthdate").observeSingleEvent(of: DataEventType.value, with: { snapshot in

            guard let birthDate = snapshot.value as? String else { return }

            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            let yearsOld = Date.diff(lhs: Date(), rhs: dateFormatter.date(from: birthDate) ?? Date())

            let formatter = DateComponentsFormatter()

            formatter.unitsStyle = .full
            formatter.allowedUnits = [.year]
            formatter.includesTimeRemainingPhrase = false
            formatter.allowsFractionalUnits = false
        })
    }

    func stopListening() {
        databasePath?.removeAllObservers()
    }
}
