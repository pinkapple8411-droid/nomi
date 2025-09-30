import Foundation
import Firebase
import SwiftUI
import OrderedCollections

class BlockController: ObservableObject {
    func blockUserProfile(blockedUser: String, userId: String) {
        let databaseRef = Database.database().reference().child("blocks").childByAutoId()

        guard
            let key = databaseRef.key
        else { return print(NomiError.guardError("BlockController -> blockUserProfile()")) }

        let timestamp = Date().timeIntervalSince1970

        let block = Block(id: key, blocked: blockedUser, blocked_by: userId, timestamp: timestamp)

        databaseRef.setValue(block.toAnyObject(), withCompletionBlock: { error, _ in
            if let error = error {
              print("Data could not be saved: \(error).")
            }
        })

    }

    func unBlockUserProfile(profileUserID: String, userId: String, blocks: OrderedDictionary<String, Block>) {
        var blockId = ""

        for(theKey, theValue) in blocks {
            if theValue.blocked == profileUserID && theValue.blocked_by == userId {
                blockId = theValue.id
            }
        }

        let evref = Database.database().reference().child("blocks").child(blockId).removeValue {
            error, _ in

            print(error)
        }
    }
}
