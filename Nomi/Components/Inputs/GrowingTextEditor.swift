import SwiftUI

struct GrowingTextEditor: UIViewRepresentable {
    @Binding var text: String
    @Binding var dynamicHeight: CGFloat
    var maxHeight: CGFloat
    var availableWidth: CGFloat

    private var minHeight: CGFloat {
        let font = UIFont.systemFont(ofSize: 17)
        let topInset = textView?.textContainerInset.top ?? 9
        let bottomInset = textView?.textContainerInset.bottom ?? 9
        return font.lineHeight + topInset + bottomInset
    }

    @State private var textView: UITextView?
    @State private var widthConstraint: NSLayoutConstraint?

    func makeUIView(context: Context) -> UITextView {
        let tv = UITextView()
        tv.isScrollEnabled = false
        tv.backgroundColor = .clear
        tv.font = UIFont.systemFont(ofSize: 17)
        tv.delegate = context.coordinator
        tv.text = text

        tv.textContainerInset = UIEdgeInsets(top: 9, left: 5, bottom: 9, right: 5)
        tv.textContainer.lineBreakMode = .byWordWrapping
        tv.textContainer.lineFragmentPadding = 0
        tv.translatesAutoresizingMaskIntoConstraints = false
        let widthCons = tv.widthAnchor.constraint(equalToConstant: availableWidth)
        widthCons.isActive = true

        DispatchQueue.main.async {
            self.textView = tv
            self.widthConstraint = widthCons
        }

        return tv
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }

        if let widthConstraint = self.widthConstraint, abs(widthConstraint.constant - availableWidth) > 1 {
            widthConstraint.constant = availableWidth
            uiView.setNeedsLayout()
        }

        let horizontalInsets = uiView.textContainerInset.left + uiView.textContainerInset.right
        uiView.textContainer.size = CGSize(width: availableWidth - horizontalInsets, height: .greatestFiniteMagnitude)

        calculateHeight(uiView: uiView)
    }

    private func calculateHeight(uiView: UITextView) {
        let fittingSize = CGSize(width: availableWidth, height: .infinity)
        let size = uiView.sizeThatFits(fittingSize)
        let newHeight = max(minHeight, size.height)
        let clampedHeight = min(newHeight, maxHeight)

        uiView.isScrollEnabled = newHeight > maxHeight

        if abs(dynamicHeight - clampedHeight) > 0.1 {
            DispatchQueue.main.async {
                self.dynamicHeight = clampedHeight
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UITextViewDelegate {
        var parent: GrowingTextEditor

        init(_ parent: GrowingTextEditor) {
            self.parent = parent
        }

        func textViewDidChange(_ textView: UITextView) {
            parent.text = textView.text
        }
    }
}
