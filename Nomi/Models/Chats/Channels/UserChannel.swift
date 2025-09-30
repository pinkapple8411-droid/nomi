import SwiftUI
import OrderedCollections
import FirebaseDatabase

class UserChannel: ObservableObject, Equatable {
    @Published var userChannels: OrderedDictionary<String, String> = [:]
    @Published var channels: OrderedDictionary<String, ChatChannel> = [:]

    static func == (lhs: UserChannel, rhs: UserChannel) -> Bool {
        return lhs.userChannels == rhs.userChannels && lhs.channels == rhs.channels
    }

    func sortChannels() {
        let sortedArray = channels.values.sorted {
            let invitedComparison = $0.invited && !$1.invited
            if invitedComparison { return true }
            if !$0.invited && $1.invited { return false }

            return ($0.messages.values.last?.timestamp ?? $0.createdAt) >
                   ($1.messages.values.last?.timestamp ?? $1.createdAt)
        }

        self.channels = OrderedDictionary(uniqueKeysWithValues: sortedArray.map { ($0.id, $0) })
    }
}
