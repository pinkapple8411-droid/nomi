import Foundation
import Combine
import UIKit

class KeyboardManager: ObservableObject {
    @Published var keyboardHeight: CGFloat = 0
    @Published var isVisibile = false

    var keyboardCancellable: Cancellable?
    var keyboardCancellableHide: Cancellable?

    init() {
        keyboardCancellable = NotificationCenter.default
            .publisher(for: UIWindow.keyboardWillShowNotification)
            .sink { [weak self] notification in
                guard let self = self else { return }

                guard let userInfo = notification.userInfo else { return }
                guard let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }

                self.isVisibile = keyboardFrame.minY < UIScreen.main.bounds.height
                self.keyboardHeight = self.isVisibile ? keyboardFrame.height : 0
            }

        keyboardCancellableHide = NotificationCenter.default
            .publisher(for: UIWindow.keyboardWillHideNotification)
            .sink { [weak self] notification in
                guard let self = self else { return }

                guard let userInfo = notification.userInfo else { return }
                guard let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }

                self.isVisibile = keyboardFrame.minY < UIScreen.main.bounds.height
                self.keyboardHeight = self.isVisibile ? keyboardFrame.height : 0
            }
    }
}
