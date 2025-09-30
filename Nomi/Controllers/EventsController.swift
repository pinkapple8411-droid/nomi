import Foundation
import Firebase
import SwiftUI

class EventsController: ObservableObject {
    var appState: AppState?
    var firebaseController: FirebaseController?

    public func joinEvent(eventId: String, userId: String) {
        let evref = Database.database().reference().child("events").child(eventId).child("participants").child(userId).setValue( "joined") {
            (error: Error?, _: DatabaseReference) in
              if let error = error {
                print("Data could not be saved: \(error).")
              }
        }
    }

    public func leaveEvent(eventId: String, userId: String) {
        let evref = Database.database().reference().child("events").child(eventId).child("participants").child(userId).removeValue {
            error, _ in
            print(error)
        }
    }
}
