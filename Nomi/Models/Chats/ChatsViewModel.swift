import Foundation
import SwiftUI

class ChatsViewModel: ObservableObject {
    @Published var creatingChat: Bool = false
    @Published var replyToMessageId: Message? = nill
    func clearReplyMode() {
        self.replyingToMessage = nil
    func setReplyTarget(message: Message) {
        self.replyingToMessage = message
    }
    }
}
