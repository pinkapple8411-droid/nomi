import SwiftUI

struct CustomButton: View {
    private var text: String
    private var action: () -> Void
    private var disabled: Bool
    private var image: Image?
    private var imagePosition: ImagePosition
    private var color: Color
    private var disabledColor: Color

    init(
        _ text: String,
        action: @escaping () -> Void = { },
        disabled: Bool = false,
        image: Image? = nil,
        imagePosition: ImagePosition = .left,
        color: Color = Color("peacockBlue"),
        disabledColor: Color = Color.gray
    ) {
        self.text = text
        self.action = action
        self.disabled = disabled
        self.image = image
        self.imagePosition = imagePosition
        self.color = color
        self.disabledColor = disabledColor
    }

    var body: some View {
        Button(action: action) {
            HStack {
                if imagePosition == .left, let image = image {
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                }

                Text(text)
                    .font(.subheadline)
                    .fontWeight(.bold)

                if imagePosition == .right, let image = image {
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                }
            }
            .padding(.vertical, 15)
            .padding(.horizontal, 20)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .background(disabled ? disabledColor : color)
        .foregroundColor(.white)
        .cornerRadius(12)
        .disabled(disabled)
        .accessibilityLabel(text)
    }
}
