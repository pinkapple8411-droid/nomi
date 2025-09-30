import SwiftUI

struct TextInputStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(Color.white.opacity(0.7))
                    .overlay(RoundedRectangle(cornerRadius: 7).stroke(Color.gray, lineWidth: 0.3))
            )
    }
}
