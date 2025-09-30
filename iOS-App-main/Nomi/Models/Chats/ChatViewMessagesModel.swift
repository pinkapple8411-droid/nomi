import Foundation
import Combine
import SwiftUI

class ChatViewMessagesModel: ObservableObject {
    @Published var toggleRefresh = false

    var currentItemTopId: String?
    var currentItemBottomId: String?
    var groupChannel: GroupChannel?
    var channel: Channel?
    var cancellable: AnyCancellable?
    var itemCount = 0
    var appState: AppState?

    func listenForMessages() {
        if let groupChannel = groupChannel {
            cancellable = groupChannel.$messages
                .sink { _ in
                    DispatchQueue.main.async {
                        self.toggleRefresh.toggle()
                    }
                }
        }

        if let channel = channel {
            cancellable = channel.$messages
                .sink { _ in
                    DispatchQueue.main.async {
                        self.toggleRefresh.toggle()
                    }
                }
        }
    }

    func reset() {
        currentItemTopId = nil
        currentItemBottomId = nil
        itemCount = 0
    }
}
