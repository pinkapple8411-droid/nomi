import Foundation
import FirebaseDatabase

protocol FirebaseModel {
    func toAnyObject() -> Any
}
