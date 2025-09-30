import Foundation
import SwiftUI

struct PasswordInput: View {

    @State var isSecureField: Bool = true
    @Binding var text: String
    var placeholder: String

    var body: some View {
        HStack {
            ZStack(alignment: .trailing) {
                Button(action: {
                    self.isSecureField.toggle()
                }) {
                    Image(systemName: self.isSecureField ? "eye.slash" : "eye")
                        .accentColor(.gray)
                }
                .padding(.horizontal, 10)
                .zIndex(1)
                if isSecureField {
                    SecureField(placeholder, text: $text, onCommit: {})
                        .textContentType(.password)
                } else {
                    TextField(placeholder, text: $text)
                }

            }
        }
    }
}
