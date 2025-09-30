import SwiftUI
import Combine

struct TextInput: View {
    @Binding var text: String
    private let isPasswordType: Bool
    private let textAlign: TextAlignment
    private let placeHolderText: String
    private let maxLength: Int

    init(text: Binding<String>,
         placeHolderText: String,
         textAlign: TextAlignment = .leading,
         isPasswordType: Bool = false) {
        _text = text
        self.placeHolderText = placeHolderText
        self.isPasswordType = isPasswordType
        self.textAlign = textAlign
        self.maxLength = 1024
    }

    init(text: Binding<String>,
         placeHolderText: String,
         textAlign: TextAlignment = .leading,
         isPasswordType: Bool = false,
         maxLength: Int) {
        _text = text
        self.placeHolderText = placeHolderText
        self.isPasswordType = isPasswordType
        self.textAlign = textAlign
        self.maxLength = maxLength
    }

    var body: some View {
        VStack(spacing: 0) {
            if isPasswordType {
                PasswordInput(text: $text, placeholder: placeHolderText)
                    .textFieldStyle(TextInputStyle())
                    .frame(maxWidth: .infinity)
                    .onReceive(Just(text)) { newValue in
                        if newValue.count > maxLength {
                            text = String(newValue.prefix(maxLength))
                        }
                    }

            } else {
                TextField(placeHolderText, text: $text)
                    .textFieldStyle(TextInputStyle())
                    .frame(maxWidth: .infinity)
                    .onReceive(Just(text)) { newValue in
                        if newValue.count > maxLength {
                            text = String(newValue.prefix(maxLength))
                        }
                    }
            }
        }
        .multilineTextAlignment(textAlign)
        .frame(maxWidth: .infinity)
    }
}
