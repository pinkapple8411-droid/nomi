import SwiftUI

struct PasswordInputModifier: ViewModifier {

    func body(content: Content) -> some View {
        content
            .disableAutocorrection(true)
            .autocapitalization(.none)
    }
}
